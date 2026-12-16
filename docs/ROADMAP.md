# 개발 로드맵

| 단계 | 직접 구현할 범위 | 완료 확인 |
| --- | --- | --- |
| 0. 개발 기반 | Android Studio, Gradle, Compose, 문서 | Debug APK 생성과 JVM 테스트·Lint 통과 |
| 1. 대기 화면 | 한국어 디지털 시계와 날짜, 상태 수집, Galaxy A23 가로 배치 | 화면을 나갔다 돌아와도 시간 갱신과 글자 크기가 정상 |
| 2. 화면 이동 | 대기 화면·대시보드·설정 이동, 뒤로 가기, DataStore로 설정 보존 | 앱 재시작 후에도 설정 유지 |
| 3. 대기 동작 | 야간 테마, 밝기·화면 유지, 일정 시간 후 대기 복귀, 빠른 설정 | 절전 정책과 밝기 동작을 실기기에서 확인 |
| 4. 미디어 | 멜론 공식 앱과 미디어 세션, 이어서 YouTube 공식 재생 흐름 | 지원되는 명령과 실패·권한 거부 경로 확인 |
| 5. 생활 기능 | 알람·타이머·스톱워치, 날씨, 사진, 캘린더, 스마트 홈 및 루틴 | 필요한 기능은 오프라인에서도 상태 유지 |
| 6. 음성·런처 | 버튼으로 시작하는 한국어 음성, 허용 범위 검증 후 호출어와 홈 모드 | 권한 거부와 재부팅 상황에서 일반 폰 사용으로 돌아갈 수 있음 |

## 먼저 작성할 Kotlin 파일

1. `feature/ambient/AmbientUiState.kt`에 시각과 날짜 등 화면에 필요한 상태를 정의한다.
2. `feature/ambient/AmbientViewModel.kt`에 시각 갱신과 생명주기를 고려한 상태 노출을 작성한다.
3. `feature/ambient/AmbientScreen.kt`에서 상태를 표시하고 미리보기로 가로 배치를 확인한다.
4. `MainActivity.kt`의 예제 화면 자리에 첫 화면을 연결한다.
5. 두 번째 화면이 생기면 `core/navigation/SmartHubNavHost.kt`와 `feature/dashboard/DashboardScreen.kt`를 작성한다.
