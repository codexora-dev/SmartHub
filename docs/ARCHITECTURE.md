# 아키텍처

단일 `:app` 모듈에 기능별 패키지를 두고 MVVM 흐름을 적용한다. 현재 진입점은 `MainActivity`이며 기존 Material 3 테마와 기본 Compose 화면을 사용한다.

## 화면 상태 흐름

1. Compose 화면이 사용자의 입력을 ViewModel의 함수로 전달한다.
2. ViewModel은 `viewModelScope`에서 작업하고 읽기 전용 `StateFlow<UiState>`를 제공한다.
3. 화면은 `collectAsStateWithLifecycle()`로 상태를 관찰한다.
4. 데이터 저장이나 외부 연동이 필요한 기능은 저장소를 거친다. 시간이나 Android 시스템 API처럼 테스트에서 대체해야 하는 입력은 필요한 시점에 경계를 둔다.

첫 기능은 `feature/ambient`에 배치한다. 화면 이동이 생기면 `core/navigation`에 `NavHost`와 목적지를 두고, 화면에는 필요한 이동 콜백을 전달한다. 공통 디자인 요소는 여러 화면에서 쓰일 때 `core/designsystem`으로 옮긴다. 기존 `ui/theme`이 디자인 토큰의 출발점이다.

DataStore Preferences는 사용자 설정에, Room은 조회와 스키마가 필요한 구조화 데이터에 사용한다. 생성자 주입으로 시작하고 Android 컴포넌트와 저장소 사이의 의존성이 늘 때 Hilt를 검토한다. 여러 화면이 공유하는 규칙이 생기면 `domain`을 도입한다. Android 미디어 세션·부팅·런처 진입점은 각 시스템 기능을 개발할 때 추가한다.

로직은 JVM 단위 테스트에서, 화면 이동과 상호작용은 Compose UI 테스트에서 다룬다. 기기 권한과 백그라운드 동작은 Galaxy A23에서도 확인한다.
