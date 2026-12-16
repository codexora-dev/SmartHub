# 자주 발생하는 오류

| 증상 | 확인 및 해결 |
| --- | --- |
| `java` 실행 실패 또는 Gradle JVM 오류 | `java -version`과 `$env:JAVA_HOME`을 확인한다. Java 25 JDK의 루트를 `JAVA_HOME`으로 사용한다. 환경 변수를 바꿨다면 VS Code 창을 새로 연 뒤 **Check Environment**를 실행한다. |
| Android SDK를 찾을 수 없음 | Android Studio의 SDK Manager에서 설치 위치를 확인한다. `local.properties`의 `sdk.dir`이 존재하면 먼저 사용한다. SDK Platform 37과 Build-Tools 36.0.0, Platform-Tools 및 Command-line Tools를 확인한다. |
| SDK Manager에서 XML 버전 경고 | Command-line Tools가 설치된 SDK 메타데이터보다 오래된 형식을 지원할 때 표시될 수 있다. 명령이 성공하면 빌드를 계속 진행할 수 있다. SDK 설치·조회가 실패할 때 SDK Manager에서 Command-line Tools 업데이트를 확인한다. |
| `adb devices -l`이 비어 있음 | 휴대전화의 개발자 옵션에서 USB 디버깅을 켜고 데이터 전송이 되는 케이블로 연결한다. 다른 포트를 시도하고 화면 잠금을 해제한다. Windows 장치 관리자에서 인식 여부를 확인한 다음 필요할 때만 제조사 USB 드라이버를 확인한다. |
| `unauthorized` 또는 `offline` | `unauthorized`는 잠금을 풀고 이 컴퓨터의 USB 디버깅 요청을 허용한다. `offline`이면 USB를 다시 연결한 뒤 **Check Devices**에서 `device`로 바뀌는지 확인한다. |
| 다른 기기 또는 여러 기기 표시 | 작업 터미널에 표시된 번호를 고른다. CLI에서는 `-Serial`로 지정한다. 연결이 끊겼다면 다시 연결하고 작업을 재실행한다. |
| 설치 실패 `INSTALL_FAILED_UPDATE_INCOMPATIBLE` / `INSTALL_FAILED_VERSION_DOWNGRADE` | 기기에 설치된 앱과 빌드의 서명 또는 버전이 다르다. 기존 앱과 같은 서명 및 설치 가능한 버전의 APK인지 확인한다. 앱 삭제는 저장 데이터에도 영향을 주므로 설치 스크립트에서 처리하지 않는다. |
| 실행할 앱 또는 APK를 찾을 수 없음 | **Run App**으로 새 Debug APK를 빌드하고 같은 기기에 설치한다. `Clean` 실행 후에는 APK를 다시 생성해야 **Install App**이나 **Open APK Folder**를 쓸 수 있다. |
| 앱 Logcat을 시작할 수 없음 | **Launch App**으로 먼저 실행한다. 이미 종료됐다면 **Crash Logs**로 해당 앱의 종료 기록과 보존된 JVM 충돌 스택을 확인한다. 로그에는 기기의 버퍼에 남아 있는 기록만 나온다. |
| Kotlin 자동 완성 또는 오류 표시 누락 | Kotlin by JetBrains 활성화, 문제 파일의 Kotlin 언어 모드, Workspace 가져오기와 **Output**의 Kotlin 채널을 확인한다. 중복 Kotlin 확장이 있다면 Workspace에서 비활성화하고 **Developer: Reload Window**를 실행한다. Android 전용 심볼은 AGP 가져오기의 실험적 지원에 영향을 받는다. |
| 스크립트 실행 정책 오류 | `Get-ExecutionPolicy -List`로 적용된 정책을 확인한다. ZIP으로 받은 경우 출처가 확인된 저장소를 Git으로 체크아웃한 뒤 다시 실행한다. 관리 환경의 제한이 있다면 IDE 터미널에서 Gradle과 ADB 명령을 개별 실행하거나 관리자에게 문의한다. |
| Ctrl+Shift+B에서 작업이 안 보임 | `SmartHub` 루트를 폴더로 열었는지, `.vscode/tasks.json`이 있는지 확인한다. `Ctrl+K Ctrl+S`에서 **Tasks: Run Build Task**와 단축키 충돌을 확인한다. |
| GitHub에 현재 파일이 안 보임 | GitHub 브랜치 선택기에서 `main`을 선택하고 `git status`와 `git branch -vv`에서 로컬 커밋이 `origin/main`에 올라갔는지 확인한다. |

무선 디버깅은 선택 사항이다. Android 11 이상에서 휴대전화의 **Wireless debugging**과 같은 네트워크의 `adb pair <IP>:<페어링 포트>`를 사용한다. 기기가 자동으로 표시되지 않으면 화면의 연결 포트로 `adb connect <IP>:<연결 포트>`를 실행한다. USB로 개발할 때는 이 설정을 건드릴 필요가 없다. [ADB 공식 안내](https://developer.android.com/tools/adb)
