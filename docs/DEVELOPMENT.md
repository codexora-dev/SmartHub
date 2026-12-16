# 개발 환경 및 빌드

## Windows 11 설정

1. VS Code에서 바탕화면의 SmartHub 폴더를 연다. 루트에 `settings.gradle.kts`와 `gradlew.bat`가 보여야 한다.
2. SDK Manager에서 Android SDK Platform 37, Build-Tools 36.0.0, Platform-Tools 및 Command-line Tools를 확인한다. 자동화는 `local.properties`의 `sdk.dir`, `ANDROID_HOME`, `ANDROID_SDK_ROOT`, Windows 기본 SDK 경로 순서로 SDK를 찾는다.
3. PowerShell의 `JAVA_HOME` 또는 `PATH`에서 Java 25 JDK를 사용할 수 있는지 확인한다. 앱의 JVM 바이트코드 대상은 11이고 Gradle 데몬의 JDK 25는 `gradle/gradle-daemon-jvm.properties`에서 지정한다.
4. VS Code에서 **SmartHub: Check Environment**를 실행한다. 이후 빌드와 ADB 작업은 Android Studio를 열지 않은 상태에서도 실행할 수 있다. Android Studio로 작업할 때는 Gradle Wrapper와 Java 25 JDK 또는 내장 Java 25 JBR을 선택하고 **File → Sync Project with Gradle Files**를 사용한다.

## PowerShell 검증

```powershell
.\gradlew.bat --version
.\gradlew.bat :app:assembleDebug
.\gradlew.bat :app:testDebugUnitTest
.\gradlew.bat :app:lintDebug
.\gradlew.bat :app:assembleDebugAndroidTest
```

Debug APK는 `app/build/outputs/apk/debug/app-debug.apk`에 있다. 테스트 결과는 `app/build/reports/tests/testDebugUnitTest/index.html`, Lint 결과는 `app/build/reports/lint-results-debug.html`에서 확인한다. `assembleDebugAndroidTest`는 기기용 테스트 APK를 생성한다. USB 디버깅을 켠 A23을 연결하고 디버깅 요청을 허용한 다음 **SmartHub: Check Devices**에서 `device` 상태가 표시되면 `Ctrl+Shift+B`를 누른다. VS Code의 작업별 사용법은 [VS Code 가이드](VSCODE_GUIDE.md)에 있다. 기기 테스트는 `.\gradlew.bat :app:connectedDebugAndroidTest`로 실행한다.

## 시스템 기능을 도입할 때

현재 매니페스트는 앱 아이콘에서 시작하는 `MainActivity`를 등록한다. 앱 자체의 권한 선언과 추가 시스템 컴포넌트는 해당 기능이 생길 때 검토한다.

| 기능 | 확인할 Android API 및 설정 |
| --- | --- |
| 네트워크·알림 | 최초 네트워크 기능에서 `INTERNET`을 추가한다. 알림 발행에는 해당 OS의 `POST_NOTIFICATIONS`, 다른 앱 알림 또는 미디어 세션 접근을 선택할 경우 알림 리스너와 사용자의 특별 접근 승인을 확인한다. |
| 음성·미디어·일정 | `RECORD_AUDIO`를 사용 시점에 요청한다. 사진 선택은 Photo Picker를 우선 검토한다. 미디어 전체 읽기와 기기 캘린더 접근이 필요하면 OS별 권한 및 거부 상태를 처리한다. Google Calendar API는 별도의 OAuth 동의가 필요하다. |
| 백그라운드 작업 | 포그라운드 서비스가 필요한 경우 목적에 맞는 서비스 유형, 권한, 시작 제한과 알림을 검토한다. |
| 정확한 알람 | 꼭 필요한 기능에서 정확한 알람 종류, 특별 접근, `canScheduleExactAlarms()` 및 권한 없는 경우의 동작을 검토한다. |
| 홈·재시작 | 홈 앱으로 등록할 때 `HOME`과 `DEFAULT` 인텐트 범주 및 사용자 선택을 확인한다. 부팅 후에는 실제 수신기와 `RECEIVE_BOOT_COMPLETED`를 도입하고 백그라운드 제한을 확인한다. |
| 화면·시스템 설정 | 현재 화면 유지에는 앱 윈도 플래그를, 밝기 제어에는 앱 윈도 밝기를 검토한다. 시스템 전체 설정을 변경하는 기능은 별도의 특별 접근이 필요한지 확인한다. |

의존성 다운로드와 앱의 런타임 네트워크 권한은 별개다. [Android 앱 권한](https://developer.android.com/guide/topics/permissions/overview), [포그라운드 서비스 유형](https://developer.android.com/develop/background-work/services/fgs/service-types), [알람 예약](https://developer.android.com/develop/background-work/services/alarms/schedule)을 참고한다.

## Git과 비밀 관리

Git 루트는 바탕화면의 SmartHub 폴더이며 작업 브랜치는 `main`, 추적 브랜치는 `origin/main`이다. GitHub 저장소의 기본 브랜치는 `master`이므로 GitHub 화면에서 작업 내용을 보려면 `main`으로 전환한다. 스테이징할 파일은 `git status`와 `git diff --cached --name-only`로 확인한다. `.vscode/`의 공통 설정과 `scripts/`는 공유하고, 개인 설정·키·캐시·APK는 Git에서 제외한다.

로컬 키와 토큰은 환경 변수나 Git에서 제외한 `secrets.properties`에 둔다. 배포 서명 정보는 `keystore.properties` 또는 CI의 비밀 저장소에서 관리한다. Gradle로 주입하더라도 APK에 포함된 값은 추출할 수 있다. 공개 클라이언트 키에는 제공자가 지원하는 앱 서명·패키지·API 범위 제한을 적용하고, 서버용 비밀은 APK에 넣지 않는다. OAuth 흐름을 사용하면 공식 네이티브 앱 인증 방식을 따르고 토큰이 로그나 리소스에 기록되지 않도록 한다.
