# SmartHub

SmartHub는 사용하지 않는 Samsung Galaxy A23을 가로형 스마트 디스플레이로 활용하는 네이티브 Android 학습 프로젝트다. Kotlin과 Jetpack Compose로 기능을 단계별로 직접 구현한다.

## 현재 상태

- 버전 `0.0.1`, 앱 ID `com.example.smarthub`, 최소 Android 12(API 31).
- 단일 `:app` 모듈과 Gradle Kotlin DSL, Compose Material 3 테마, 기본 `Hello Android!` 화면이 있다.
- 대기 화면, 시계, 대시보드, 멜론, YouTube, 음성 비서와 스마트 홈은 개발 계획에 있다.

## 시작하기

1. VS Code에서 바탕화면의 `SmartHub` 폴더를 열고 Kotlin 파일을 작성한다.
2. Galaxy A23에서 USB 디버깅을 켜고 연결한 뒤 `Ctrl+Shift+B`를 누른다. **SmartHub: Run App**이 Debug APK를 빌드하고 선택한 기기에 설치해 실행한다.
3. 기기 없이 빌드할 때는 **Tasks: Run Task → SmartHub: Build Debug APK**를 선택한다. APK 위치는 **SmartHub: Open APK Folder**로 열 수 있다.

JDK 25, Android SDK Platform 37, Build-Tools 36.0.0 및 Platform-Tools를 사용한다. Android Studio는 SDK 관리와 Compose 미리보기에 사용할 수 있다. [VS Code 사용법](docs/VSCODE_GUIDE.md)과 [문제 해결](docs/TROUBLESHOOTING.md)을 참고한다.

```powershell
.\gradlew.bat --version
.\gradlew.bat :app:assembleDebug :app:testDebugUnitTest :app:lintDebug
```

Debug APK는 `app/build/outputs/apk/debug/app-debug.apk`에 생성된다.

- 시작과 설정은 [개발 환경](docs/DEVELOPMENT.md)과 [의존성](docs/DEPENDENCIES.md).
- 제품 범위와 화면 방향은 [기획](docs/PLAN.md)과 [UI/UX](docs/DESIGN.md).
- Kotlin 작업 순서는 [로드맵](docs/ROADMAP.md), [아키텍처](docs/ARCHITECTURE.md), [파일 구조](docs/FILE_TREE.md).
- 검증과 변경 기록은 [진행 현황](docs/PROGRESS.md), [문제 및 제한](docs/ISSUES.md), [변경 이력](docs/CHANGELOG.md).
