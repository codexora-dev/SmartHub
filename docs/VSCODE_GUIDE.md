# VS Code에서 SmartHub 개발하기

## 프로젝트 열기

1. VS Code의 **File → Open Folder**에서 바탕화면의 `SmartHub` 폴더를 선택한다. 탐색기 루트에서 `settings.gradle.kts`, `gradlew.bat`, `.vscode/`를 확인한다.
2. Extensions의 `@recommended`에서 **Kotlin by JetBrains**가 활성화되어 있는지 확인한다. Kotlin 파일을 열면 언어 서버가 시작된다. Gradle 가져오기가 끝날 때까지 기다린다.
3. 명령 팔레트(`Ctrl+Shift+P`)에서 **Tasks: Run Task**를 열고 **SmartHub: Check Environment**를 실행한다.

Kotlin 자동 완성은 `Ctrl+Space`, 문서 포맷은 `Shift+Alt+F`를 사용한다. `Ctrl+Shift+M`에서 편집기 진단과 Tasks가 인식한 컴파일 오류를 볼 수 있다. 빌드 실패 시 **Terminal** 탭에서 첫 오류와 파일 위치를 확인한다. Kotlin 확장의 AGP 가져오기는 실험적이므로 Android 심볼 분석이 불완전할 수 있다. 프로젝트 오류 판정은 Gradle 빌드 및 테스트 결과를 기준으로 한다. [Kotlin Language Server](https://kotlinlang.org/docs/kotlin-lsp.html)

## Kotlin 파일과 패키지 만들기

VS Code 탐색기에서 `app/src/main/java/com/example/smarthub`를 연다. 새 기능 패키지가 필요하면 그 아래에 `feature/ambient` 폴더를 만든다. 그 안에서 **New File**로 `AmbientScreen.kt`를 만들고 첫 줄에 `package com.example.smarthub.feature.ambient`를 쓴다. 폴더와 패키지 선언을 맞춘 뒤 같은 패키지에 상태와 ViewModel 파일을 차례로 작성한다. [개발 로드맵](ROADMAP.md)에 권장 순서가 있다.

## 빌드, 설치 및 로그

| 작업 | 동작 |
| --- | --- |
| SmartHub: Run App | 환경 및 ADB 확인 → 기기 선택 → APK 빌드 → 설치 → 실행. `Ctrl+Shift+B`로 실행한다. |
| SmartHub: Build Debug APK | 기기 없이 Debug APK를 생성한다. |
| SmartHub: Install App | 생성된 Debug APK를 선택한 기기에 설치하거나 업데이트한다. |
| SmartHub: Launch App | 선택한 기기에 설치된 앱을 연다. |
| SmartHub: Restart App | 앱을 강제 종료하고 다시 연다. |
| SmartHub: Stop App | 앱 프로세스를 종료한다. |
| SmartHub: Check Devices | 연결된 기기의 일련번호, ADB 상태 및 모델을 표시한다. |
| SmartHub: Logcat | 실행 중인 앱의 현재 PID 로그를 실시간 표시한다. `Ctrl+C` 또는 **Tasks: Terminate Task**로 종료한다. 앱을 재시작한 뒤에는 로그 작업도 다시 실행한다. |
| SmartHub: Crash Logs | 앱의 프로세스 종료 기록과 현재 충돌 버퍼에 남아 있는 JVM 충돌 스택을 출력한다. |
| SmartHub: Run Tests | JVM 단위 테스트를 실행한다. |
| SmartHub: Lint | Android Lint 검사를 실행한다. |
| SmartHub: Clean | Gradle이 관리하는 빌드 결과물을 정리한다. 기기 데이터는 유지된다. |
| SmartHub: Check Environment | Android SDK, JDK, Gradle Wrapper, ADB, Git, SDK Manager를 확인한다. |
| SmartHub: Open APK Folder | 파일 탐색기에서 Debug APK 폴더를 연다. |

A23 한 대가 `device` 상태이고 알려진 모델 접두어(`SM-A235` 또는 `SM-A236`)로 표시되면 자동 선택한다. 그 밖의 모델이나 기기 여러 대가 보이면 터미널에 표시된 번호에서 고른다. `Enter`만 누르면 취소한다. 기기 번호 선택은 빌드 전에 끝나며, 나머지 명령은 그 일련번호로 고정된다. 터미널에서 일련번호를 직접 지정할 때는 다음처럼 실행한다.

```powershell
.\scripts\smarthub.ps1 -Action Run -Serial '표시된-일련번호'
```

기기가 없으면 **Build Debug APK**를 사용한다. APK는 `app/build/outputs/apk/debug/app-debug.apk`에 생성되며 기본 탐색기에서 `build`를 숨기므로 **Open APK Folder**로 열면 된다. 스크립트는 Gradle의 `output-metadata.json`에서 APK 이름과 앱 ID를 읽고, 실행할 컴포넌트는 기기 패키지 관리자에서 찾는다. **Install App**은 마지막으로 빌드한 파일을 사용하므로 변경 사항을 바로 설치하려면 **Run App**을 선택한다.

추가 단축키가 필요하면 `Ctrl+K Ctrl+S`로 Keyboard Shortcuts를 열고 **Preferences: Open Keyboard Shortcuts (JSON)**을 선택한다. 기존 배열에서 빈 단축키에 다음 항목을 추가한다. 저장 전 같은 조합이 사용 중인지 Keyboard Shortcuts에서 확인한다.

```json
{
  "key": "ctrl+alt+l",
  "command": "workbench.action.tasks.runTask",
  "args": "SmartHub: Logcat"
}
```

빌드·설치·실행은 VS Code Tasks의 Gradle 및 ADB 자동화다. Compose 미리보기나 중단점 기반 Android 디버깅이 필요하면 Android Studio를 사용한다. [VS Code Tasks](https://code.visualstudio.com/docs/debugtest/tasks)

## 확장 프로그램

| 확장 프로그램 | Marketplace ID | 상태 및 용도 |
| --- | --- | --- |
| Kotlin by JetBrains | `jetbrains.kotlin-server` | JetBrains의 Kotlin 편집기. 현재 Alpha이며 AGP 가져오기는 실험적이다. Kotlin 언어 서버는 이 확장 한 개를 활성화한다. |
| Gradle for Java | `vscjava.vscode-gradle` | Microsoft의 Gradle 작업 탐색용. SmartHub 작업은 프로젝트 Wrapper로 실행한다. |
| XML | `redhat.vscode-xml` | Red Hat의 매니페스트와 리소스 XML 편집용. |
| Even Better TOML | `tamasfe.even-better-toml` | tamasfe의 Version Catalog 편집용. Marketplace에서 Preview로 표시된다. |
| Error Lens | `usernamehw.errorlens` | usernamehw의 편집기 진단 인라인 표시용. |
| GitHub Pull Requests | `github.vscode-pull-request-github` | GitHub의 PR·이슈 확인용. Git 커밋과 Push는 CLI만으로도 가능하다. |
| Android Gradle Tools | `androidgradletools.android-ide-extension` | 독립 게시자의 Android 패널. 이미 설치되어 있으며 SmartHub 작업과 겹치는 빌드·ADB 용도는 선택 사항이다. |
| GitLens | `eamodio.gitlens` | GitKraken의 Git 기록 탐색용 선택 확장. |
| Material Icon Theme | `pkief.material-icon-theme` | Philipp Kief의 아이콘 테마 선택 확장. |
| Korean Language Pack | `ms-ceintl.vscode-language-pack-ko` | Microsoft의 한국어 UI 선택 확장. 현재 편집기는 한국어로 표시된다. 설치 목록에 표시된 1.148용 언어 팩은 VS Code 1.148 이상이 필요하므로 1.146에서 다시 설치할 경우 호환 버전을 선택한다. |

위 표의 앞 6개는 `.vscode/extensions.json`에 권장으로 등록되어 있다. Kotlin by JetBrains의 이전 ID `jetbrains.kotlin` 또는 별도 Kotlin 언어 서버를 설치한 경우 이 작업공간에서 중복 확장을 비활성화한다.

## GitHub에 변경 사항 올리기

Source Control에서 변경을 확인하고 필요한 파일만 `+`로 스테이징한다. 커밋 메시지를 입력하고 **Commit**, 이어서 **Push**를 실행한다. 터미널에서는 `git status`, 파일을 지정한 `git add`, `git diff --cached`, `git commit -m "메시지"`, `git push origin main`을 사용한다. 현재 작업 브랜치는 `main`이다. 이 작업공간의 Git 설정은 상위 폴더의 별도 저장소를 자동으로 열지 않도록 지정했다. GitHub에서 저장소를 열면 기본 브랜치인 `master`가 먼저 표시될 수 있으므로 브랜치 선택기에서 `main`을 선택한다.
