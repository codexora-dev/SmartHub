# 개발 진행 현황

2026-12-16 기준 `0.0.1` 개발 기반을 구축했다. 앱 아이콘에서 시작하면 기존 Compose 예제 화면이 표시된다.

## 검증 결과

| 범위 | 결과 |
| --- | --- |
| Android Studio 프로젝트 열기 및 Gradle Sync | 성공. Android 뷰에 `:app`과 Gradle Scripts가 표시되며 Sync 결과가 `BUILD SUCCESSFUL`이다. |
| Gradle Wrapper | `--version` 성공. Gradle 9.6.0, Java 25. |
| Debug APK | `:app:assembleDebug` 성공. Kotlin 및 Compose 컴파일, 리소스 처리, 매니페스트 병합, APK 서명 검증을 완료했다. |
| JVM 단위 테스트 | `:app:testDebugUnitTest` 성공. 기존 예제 1개 통과. |
| Lint | `:app:lintDebug` 성공. 오류 0건, 경고 21건. [경고 내역](ISSUES.md). |
| Android 테스트 APK | `:app:assembleDebugAndroidTest` 성공. |
| Android 17 에뮬레이터 | Debug APK 설치, `MainActivity` 실행, 가로 방향의 `Hello Android!` 표시를 확인했다. 기존 기기용 예제 1개가 통과했다. |
| Galaxy A23 | ADB에 연결된 실기기가 없어 실제 설치와 회전 확인은 남아 있다. |
| GitHub | SmartHub 폴더가 독립 Git 루트다. 로컬 `main`과 GitHub의 `origin/main`이 동일한 커밋을 가리키는지 확인했다. |

## VS Code 개발 환경 및 자동화

- VS Code 1.146.0에서 SmartHub 폴더와 `MainActivity.kt`를 열었다. Kotlin by JetBrains 0.0.162로 Gradle 프로젝트 가져오기와 Material 3 `Scaffold` 자동 완성 후보를 확인했다.
- VS Code의 **Run Task** 목록에 SmartHub 작업 14개가 표시된다. `Ctrl+Shift+B`의 기본 작업은 **SmartHub: Run App**으로 설정했다. 빌드·설치·실행 흐름은 같은 PowerShell 스크립트를 실행해 검증했다.
- Android Studio를 닫은 상태에서 환경 점검, Kotlin·Compose 재컴파일, 매니페스트 병합, Debug APK 생성, 단위 테스트 1개와 Lint를 확인했다. Lint는 오류 0건, 경고 21건이다.
- Android 17 에뮬레이터에서 선택한 일련번호로 빌드·설치·실행, 종료·재실행, PID 기준 Logcat과 유도한 JVM 충돌의 스택을 확인했다.
- 모의 ADB 기기로 미연결·승인 대기·오프라인·복수 기기 선택·잘못된 일련번호·빌드 실패 처리를 검증했다. 실물 Galaxy A23에서는 USB 연결과 설치·실행 확인이 남아 있다.

## 다음 마일스톤

Galaxy A23에서 기본 앱을 한 번 실행한 다음, 한국어 디지털 시계가 있는 대기 화면을 직접 작성한다. 작성 순서는 [개발 로드맵](ROADMAP.md)에 있다.
