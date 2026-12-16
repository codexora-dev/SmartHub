[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('Run', 'Build', 'Install', 'Launch', 'Restart', 'Stop', 'Devices', 'Logcat',
        'CrashLogs', 'Test', 'Lint', 'Clean', 'CheckEnvironment', 'OpenApkFolder')]
    [string]$Action,
    [string]$Serial
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$wrapper = Join-Path $projectRoot 'gradlew.bat'
$apkFolder = Join-Path $projectRoot 'app\build\outputs\apk\debug'
$originalAndroidHome = $env:ANDROID_HOME
$logTag = '[SmartHub]'

function Invoke-Tool([string]$Executable, [string[]]$Arguments) {
    & $Executable @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "$(Split-Path -Leaf $Executable) 명령 실패 (종료 코드 $LASTEXITCODE). 위 출력을 확인하세요."
    }
}

function Get-SdkRoot {
    $localProperties = Join-Path $projectRoot 'local.properties'
    if (Test-Path -LiteralPath $localProperties -PathType Leaf) {
        $sdkEntry = Select-String -LiteralPath $localProperties -Pattern '^\s*sdk\.dir\s*=\s*(.+)$' |
            Select-Object -Last 1
        if ($sdkEntry) {
            $sdkPath = $sdkEntry.Matches[0].Groups[1].Value.Trim().Replace('\:', ':').Replace('\\', '\').Replace('\ ', ' ')
            if (!(Test-Path -LiteralPath $sdkPath -PathType Container)) {
                throw 'local.properties의 sdk.dir 경로를 찾을 수 없습니다. Android SDK 경로를 확인하세요.'
            }
            return $sdkPath
        }
    }

    $candidates = @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT)
    if ($env:LOCALAPPDATA) {
        $candidates += (Join-Path $env:LOCALAPPDATA 'Android\Sdk')
    }
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Container)) {
            return $candidate
        }
    }
    throw 'Android SDK를 찾을 수 없습니다. ANDROID_HOME 또는 local.properties의 sdk.dir을 확인하세요.'
}

function Get-JavaPath {
    if ($env:JAVA_HOME) {
        $java = Join-Path $env:JAVA_HOME 'bin\java.exe'
        if (!(Test-Path -LiteralPath $java -PathType Leaf)) {
            throw 'JAVA_HOME의 bin\java.exe를 찾을 수 없습니다. JDK 25 설치 경로를 확인하세요.'
        }
        return $java
    }
    $java = Get-Command java.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (!$java) {
        throw 'Java를 찾을 수 없습니다. JDK 25의 JAVA_HOME 또는 PATH를 확인하세요.'
    }
    return $java.Source
}

function Get-AdbPath([string]$SdkRoot) {
    $adb = Join-Path $SdkRoot 'platform-tools\adb.exe'
    if (!(Test-Path -LiteralPath $adb -PathType Leaf)) {
        throw 'Android SDK의 platform-tools\adb.exe를 찾을 수 없습니다. SDK Platform-Tools 설치를 확인하세요.'
    }
    return $adb
}

function Invoke-Gradle([string]$Task) {
    if (!(Test-Path -LiteralPath $wrapper -PathType Leaf)) {
        throw '프로젝트 루트에서 gradlew.bat를 찾을 수 없습니다.'
    }

    Push-Location -LiteralPath $projectRoot
    try {
        Invoke-Tool $wrapper @($Task, '--console=plain')
    } finally {
        Pop-Location
    }
}

function Get-Devices([string]$Adb) {
    foreach ($line in (Invoke-Tool $Adb @('devices', '-l'))) {
        $line = $line.Trim()
        if ($line -match '^(?<serial>(?!\*|List\s)\S+)\s+(?<state>no permissions|device|unauthorized|offline|recovery|sideload|bootloader|authorizing|connecting|rescue|host)(?:\s+(?<details>.*))?$') {
            $model = [regex]::Match($Matches.details, '(?:^|\s)model:(\S+)').Groups[1].Value
            [pscustomobject]@{
                Serial = $Matches.serial
                State = $Matches.state
                Model = $model
            }
        }
    }
}

function Show-Devices([object[]]$Devices) {
    for ($index = 0; $index -lt $Devices.Count; $index++) {
        $item = $Devices[$index]
        Write-Host ("[{0}] {1}  {2}  {3}" -f ($index + 1), $item.Serial, $item.State, $item.Model)
    }
}

function Select-Device([object[]]$Devices, [string]$RequestedSerial) {
    if (!$Devices.Count) {
        throw '연결된 Android 기기가 없습니다. A23을 데이터 지원 USB 케이블로 연결하고 USB 디버깅을 켜세요.'
    }

    if ($RequestedSerial) {
        $selected = $Devices | Where-Object Serial -CEQ $RequestedSerial
        if (!$selected) {
            Show-Devices $Devices
            throw "지정한 기기 '$RequestedSerial'가 연결되어 있지 않습니다."
        }
    } elseif ($Devices.Count -eq 1 -and (
        $Devices[0].State -ne 'device' -or $Devices[0].Model -match '^SM[-_]A23[56]')) {
        $selected = $Devices[0]
    } else {
        Show-Devices $Devices
        if (!($Devices | Where-Object State -EQ 'device')) {
            throw '사용 가능한 기기가 없습니다. 휴대전화 잠금을 풀고 USB 디버깅 승인 및 연결 상태를 확인하세요.'
        }
        $number = 0
        $choice = Read-Host '작업할 기기 번호를 입력하세요 (취소하려면 Enter)'
        if (!([int]::TryParse($choice, [ref]$number)) -or $number -lt 1 -or $number -gt $Devices.Count) {
            throw '유효한 기기를 선택하지 않았습니다.'
        }
        $selected = $Devices[$number - 1]
    }

    switch ($selected.State) {
        'device' { return $selected }
        'unauthorized' { throw 'USB 디버깅 승인이 필요합니다. 휴대전화 잠금을 풀고 이 PC의 디버깅 요청을 허용하세요.' }
        'offline' { throw 'ADB 기기가 오프라인입니다. 잠금을 풀고 USB 케이블을 연결한 뒤 다시 확인하세요.' }
        default { throw "기기 상태가 '$($selected.State)'입니다. Android가 부팅되어 ADB의 device 상태인지 확인하세요." }
    }
}

function Get-DebugMetadata {
    $metadataPath = Join-Path $apkFolder 'output-metadata.json'
    if (Test-Path -LiteralPath $metadataPath -PathType Leaf) {
        return (Get-Content -Raw -LiteralPath $metadataPath -Encoding UTF8 | ConvertFrom-Json)
    }
}

function Get-DebugApk {
    $metadata = Get-DebugMetadata
    if (!$metadata) {
        throw 'Debug APK 정보가 없습니다. 먼저 SmartHub: Build Debug APK를 실행하세요.'
    }
    $outputs = @($metadata.elements | Where-Object { $_.type -eq 'SINGLE' })
    if ($outputs.Count -ne 1 -or $outputs[0].outputFile -notmatch '^[^\\/]+\.apk$') {
        throw '단일 Debug APK를 확인할 수 없습니다. 빌드 출력의 변형 및 APK 분할 설정을 확인하세요.'
    }
    $apk = Join-Path $apkFolder $outputs[0].outputFile
    if (!(Test-Path -LiteralPath $apk -PathType Leaf)) {
        throw '빌드 정보에 기록된 Debug APK가 없습니다. SmartHub: Build Debug APK를 다시 실행하세요.'
    }
    return $apk
}

function Get-AppId {
    $applicationId = (Get-DebugMetadata).applicationId
    if (!$applicationId) {
        # An already-installed app can be launched after a local Gradle clean.
        $buildScript = Join-Path $projectRoot 'app\build.gradle.kts'
        $declaration = Select-String -LiteralPath $buildScript -Pattern '^\s*applicationId\s*=\s*"([^"]+)"' |
            Select-Object -First 1
        if ($declaration) {
            $applicationId = $declaration.Matches[0].Groups[1].Value
        }
    }
    if ($applicationId -notmatch '^[A-Za-z][A-Za-z0-9_]*(?:\.[A-Za-z][A-Za-z0-9_]*)+$') {
        throw '앱 ID를 읽을 수 없습니다. SmartHub: Build Debug APK를 실행해 Debug 빌드 정보를 생성하세요.'
    }
    return $applicationId
}

function Install-App([string]$Adb, [string]$TargetSerial) {
    $apk = Get-DebugApk
    Write-Host "$logTag APK 설치 중: $apk"
    Invoke-Tool $Adb @('-s', $TargetSerial, 'install', '-r', $apk)
}

function Start-App([string]$Adb, [string]$TargetSerial, [string]$AppId) {
    $resolved = Invoke-Tool $Adb @('-s', $TargetSerial, 'shell', 'cmd', 'package', 'resolve-activity', '--brief',
        '-a', 'android.intent.action.MAIN', '-c', 'android.intent.category.LAUNCHER', $AppId)
    $componentPattern = '^' + [regex]::Escape($AppId) + '/[A-Za-z0-9_.$]+$'
    $component = $resolved | Where-Object { $_.Trim() -cmatch $componentPattern } | Select-Object -Last 1
    if (!$component) {
        throw "$AppId 앱을 실행할 수 없습니다. 대상 기기에 Debug APK가 설치되어 있는지 확인하세요."
    }

    $result = Invoke-Tool $Adb @('-s', $TargetSerial, 'shell', 'am', 'start', '-W', '-n', $component.Trim())
    $result | Write-Host
    if (!($result -match '^Status:\s*ok\s*$')) {
        throw "Android에서 $AppId 실행 성공 상태를 반환하지 않았습니다. 위 출력을 확인하세요."
    }
    Write-Host "$logTag 앱 실행 완료: $AppId"
}

function Stop-App([string]$Adb, [string]$TargetSerial, [string]$AppId) {
    Invoke-Tool $Adb @('-s', $TargetSerial, 'shell', 'am', 'force-stop', $AppId)
    Write-Host "$logTag 앱 종료: $AppId"
}

function Show-AppLog([string]$Adb, [string]$TargetSerial, [string]$AppId) {
    $appProcessId = ((& $Adb -s $TargetSerial shell pidof -s $AppId) -join '').Trim()
    if ($LASTEXITCODE -ne 0 -or $appProcessId -notmatch '^\d+$') {
        throw '실행 중인 앱 프로세스가 없습니다. SmartHub: Launch App을 실행하고 다시 시도하세요.'
    }
    Write-Host "$logTag $AppId (PID $appProcessId) 로그를 표시합니다. Ctrl+C로 끝냅니다."
    Invoke-Tool $Adb @('-s', $TargetSerial, 'logcat', "--pid=$appProcessId", '-v', 'threadtime')
}

function Show-CrashLogs([string]$Adb, [string]$TargetSerial, [string]$AppId) {
    Write-Host "$logTag $AppId 프로세스 종료 기록"
    Invoke-Tool $Adb @('-s', $TargetSerial, 'shell', 'dumpsys', 'activity', 'exit-info', $AppId)

    Write-Host "$logTag $AppId JVM 충돌 스택"
    $pending = @{}
    $matched = @{}
    $found = $false
    $appProcessPattern = '^Process: ' + [regex]::Escape($AppId) + '(?::[^,]+)?, PID: \d+'
    $lines = Invoke-Tool $Adb @('-s', $TargetSerial, 'logcat', '-b', 'crash', '-d', '-v', 'threadtime',
        'AndroidRuntime:E', '*:S')
    foreach ($line in $lines) {
        if ($line -notmatch '^\S+\s+\S+\s+(?<processId>\d+)\s+\d+\s+E\s+AndroidRuntime\s*:\s(?<message>.*)$') {
            continue
        }
        $processId = $Matches.processId
        $message = $Matches.message
        if ($message -match '^FATAL EXCEPTION') {
            $pending[$processId] = $line
            $matched[$processId] = $false
        } elseif ($pending.ContainsKey($processId) -and $message -cmatch $appProcessPattern) {
            $pending[$processId]
            $line
            $matched[$processId] = $true
            $found = $true
        } elseif ($matched[$processId]) {
            $line
        }
    }
    if (!$found) {
        Write-Host "$logTag 현재 충돌 버퍼에 이 앱의 JVM 충돌 스택이 없습니다."
    }
}

try {
    if ($Action -eq 'OpenApkFolder') {
        [void](Get-DebugApk)
        Invoke-Item -LiteralPath $apkFolder
        return
    }

    $sdkRoot = Get-SdkRoot
    $env:ANDROID_HOME = $sdkRoot

    if ($Action -in @('Run', 'CheckEnvironment')) {
        Write-Host "$logTag Android SDK: $sdkRoot"
        Invoke-Tool (Get-JavaPath) @('--version')
        Invoke-Gradle '--version'
    }

    switch ($Action) {
        'Build' {
            Invoke-Gradle ':app:assembleDebug'
            Write-Host "$logTag Debug APK: $(Get-DebugApk)"
            return
        }
        'Test' { Invoke-Gradle ':app:testDebugUnitTest'; return }
        'Lint' { Invoke-Gradle ':app:lintDebug'; return }
        'Clean' { Invoke-Gradle 'clean'; return }
    }

    $adb = Get-AdbPath $sdkRoot
    if ($Action -eq 'CheckEnvironment') {
        Invoke-Tool $adb @('version')
        $git = Get-Command git.exe -CommandType Application | Select-Object -First 1
        Invoke-Tool $git.Source @('--version')
        $sdkManager = Join-Path $sdkRoot 'cmdline-tools\latest\bin\sdkmanager.bat'
        if (!(Test-Path -LiteralPath $sdkManager -PathType Leaf)) {
            throw 'Android SDK Command-line Tools (latest)를 찾을 수 없습니다. SDK Manager에서 설치하세요.'
        }
        Invoke-Tool $sdkManager @('--version')
        Write-Host "$logTag 환경 점검 완료"
        return
    }

    $devices = @(Get-Devices $adb)
    if ($Action -eq 'Devices') {
        if ($devices.Count) { Show-Devices $devices }
        else { Write-Host "$logTag 연결된 Android 기기가 없습니다." }
        return
    }

    $device = Select-Device $devices $Serial
    $targetSerial = $device.Serial
    Write-Host "$logTag 대상 기기: $targetSerial $($device.Model)"

    if ($Action -eq 'Run') {
        $android = Invoke-Tool $adb @('-s', $targetSerial, 'shell', 'getprop', 'ro.build.version.release')
        $api = Invoke-Tool $adb @('-s', $targetSerial, 'shell', 'getprop', 'ro.build.version.sdk')
        Write-Host "$logTag Android $android (API $api)"
        Invoke-Gradle ':app:assembleDebug'
        Install-App $adb $targetSerial
        Start-App $adb $targetSerial (Get-AppId)
        return
    }

    switch ($Action) {
        'Install' { Install-App $adb $targetSerial }
        'Launch' { Start-App $adb $targetSerial (Get-AppId) }
        'Restart' {
            $appId = Get-AppId
            Stop-App $adb $targetSerial $appId
            Start-App $adb $targetSerial $appId
        }
        'Stop' { Stop-App $adb $targetSerial (Get-AppId) }
        'Logcat' { Show-AppLog $adb $targetSerial (Get-AppId) }
        'CrashLogs' { Show-CrashLogs $adb $targetSerial (Get-AppId) }
    }
} catch {
    [Console]::Error.WriteLine("$logTag $($_.Exception.Message)")
    exit 1
} finally {
    $env:ANDROID_HOME = $originalAndroidHome
}

