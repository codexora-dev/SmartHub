# 문제 및 기술적 제한

| 항목 | 상태 및 확인할 내용 |
| --- | --- |
| Android Studio 로딩 | 최초에는 프로젝트 루트 설정과 앱 소스가 누락됐다. 백업에 있던 Gradle 파일과 앱 모듈을 복구했다. |
| Gradle Wrapper | 백업 JAR의 SHA-256이 공식 9.6.0 JAR과 달라, 공식 체크섬으로 검증한 JAR을 적용했다. |
| SDK 로컬 경로 | Windows 경로의 드라이브 구분자와 역슬래시를 Java properties 형식으로 이스케이프한 뒤 Lint를 다시 실행했다. |
| Lint 경고 | 오류 0건, 경고 21건. 의존성 업데이트 안내 12건, 방향 지정 1건, 기존 예제의 SDK 버전 분기 1건, 미사용 템플릿 색상 7건이다. |
| Git 브랜치 | SmartHub 폴더가 독립 Git 루트다. `main`은 `origin/main`을 추적한다. GitHub 저장소 기본 브랜치는 `master`로 확인되어 GitHub 화면에서는 `main`을 선택해야 현재 코드가 보인다. |
| VS Code Kotlin 분석 | Kotlin by JetBrains의 가져오기가 성공했다. Android Gradle Plugin 지원은 실험적이다. 편집기 진단과 Gradle 컴파일 결과가 다르면 우선 Gradle 빌드 출력을 확인한다. |
| SDK XML 메타데이터 | SDK Command-line Tools 20.0은 일부 XML v4 메타데이터에서 경고를 출력했다. SDK Manager 버전 조회와 Debug 빌드는 성공했다. |
| Galaxy A23 | 환경 구축 시점에 ADB에 연결된 기기가 없었다. 실제 가로 모드, 화면 표시, 설치 및 실행 테스트가 남았다. |
| 대화면 회전 | Android 17 대상 앱은 큰 화면에서 시스템이 방향 지정 값을 무시할 수 있다. 실제 화면은 가로를 우선 설계하되 창의 실제 크기에 따라 배치한다. |
| 멜론 | 공개 API 제공 여부, 미디어 세션 접근, 재생 위치 제어, 검색과 곡 지정 재생은 별도로 검증한다. 공식 앱과 허용된 접근을 사용한다. |
| YouTube 및 음성 | 공식 플레이어·앱으로 가능한 범위와 정책을 확인한다. 음성 입력은 버튼 호출부터 구현하고, 상시 호출어·백그라운드 동작은 OS 제한과 기기 조건을 먼저 검증한다. |
| 배포 | 앱 ID는 복구한 `com.example.smarthub`이다. 공개 배포가 구체화되면 식별자와 서명 전략을 확정한다. |

Android 17 동작은 [Android Developers의 방향 및 창 크기 가이드](https://developer.android.com/develop/adaptive-apps/guides/app-orientation-aspect-ratio-resizability)를 참고한다.
