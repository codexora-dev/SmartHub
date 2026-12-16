# SmartHub

SmartHub는 사용하지 않는 Samsung Galaxy A23을 가로형 스마트 디스플레이로 활용하는 네이티브 Android 학습 프로젝트다. Kotlin과 Jetpack Compose로 기능을 단계별로 직접 구현한다.

## 현재 상태

- 버전 `0.0.1`, 앱 ID `com.example.smarthub`, 최소 Android 12(API 31).
- 단일 `:app` 모듈과 Gradle Kotlin DSL, Compose Material 3 테마, 기본 `Hello Android!` 화면이 있다.
- 대기 화면, 시계, 대시보드, 멜론, YouTube, 음성 비서와 스마트 홈은 개발 계획에 있다.

## 시작하기

Android Studio에서 이 폴더를 열고 **Sync Project with Gradle Files**를 실행한다. Gradle JDK는 Java 25가 필요하고, SDK Manager에서 Android SDK Platform 37 및 Build-Tools 36.0.0을 확인한다.

```powershell
.\gradlew.bat --version
.\gradlew.bat :app:assembleDebug :app:testDebugUnitTest :app:lintDebug
```

Debug APK는 `app/build/outputs/apk/debug/app-debug.apk`에 생성된다.

- 시작과 설정은 [개발 환경](docs/DEVELOPMENT.md)과 [의존성](docs/DEPENDENCIES.md).
- 제품 범위와 화면 방향은 [기획](docs/PLAN.md)과 [UI/UX](docs/DESIGN.md).
- Kotlin 작업 순서는 [로드맵](docs/ROADMAP.md), [아키텍처](docs/ARCHITECTURE.md), [파일 구조](docs/FILE_TREE.md).
- 검증과 변경 기록은 [진행 현황](docs/PROGRESS.md), [문제 및 제한](docs/ISSUES.md), [변경 이력](docs/CHANGELOG.md).
