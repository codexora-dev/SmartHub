# 의존성

## 빌드 도구

| 항목 | 버전 / 설정 |
| --- | --- |
| Gradle Wrapper | 9.6.0, 배포 ZIP SHA-256 검증 |
| Android Gradle Plugin | 9.5.3 |
| 앱 Kotlin 및 Compose 컴파일러 플러그인 | 2.2.10, AGP 내장 Kotlin |
| Gradle JVM | Java 25 |
| 앱 Java 및 Kotlin 바이트코드 대상 | JVM 11 |
| Android SDK | compileSdk 37, targetSdk 37, minSdk 31 |

Gradle이 자신의 스크립트 실행에 사용하는 내장 Kotlin 버전은 `gradlew --version`에 표시된다. 앱 소스 컴파일러는 AGP와 Compose 플러그인 설정으로 결정된다. [AGP 9.5 호환성](https://developer.android.com/build/releases/agp-9-5-0-release-notes), [AGP 내장 Kotlin](https://developer.android.com/build/migrate-to-built-in-kotlin), [Gradle Java 호환성](https://docs.gradle.org/current/userguide/compatibility.html).

## 앱과 테스트

| 의존성 | 카탈로그 버전 | 용도 |
| --- | --- | --- |
| Compose BOM | 2026.02.01 | Compose UI, tooling, Material 3, Compose UI Test 버전 정렬 |
| AndroidX Activity Compose | 1.8.0 | Activity에서 Compose 시작 |
| AndroidX Core KTX | 1.10.1 | Android Kotlin 확장 |
| AndroidX Lifecycle | 2.10.0 | Runtime, 생명주기에 맞춘 상태 관찰, Compose ViewModel |
| Navigation Compose | 2.9.5 | 다음 단계의 화면 이동 |
| Kotlin Coroutines Android | 1.10.2 | 코루틴, `Dispatchers.Main`, `StateFlow` |
| DataStore Preferences | 1.2.0 | 다음 단계의 사용자 설정 저장 |
| JUnit | 4.13.2 | JVM 단위 테스트 |
| AndroidX Test JUnit / Espresso | 1.1.5 / 3.5.1 | 기기용 예제와 UI 테스트 기반 |

표에는 직접 선언한 버전을 적었다. 현재 Debug 런타임에서는 Compose UI 1.10.4, Material 3 1.4.0, Activity Compose 1.8.2와 Core KTX 1.16.0이 해석된다. 실제로 선택된 전이 버전은 `.\gradlew.bat :app:dependencies --configuration debugRuntimeClasspath`로 확인한다. Compose의 정확한 라이브러리 버전은 [BOM 매핑](https://developer.android.com/develop/ui/compose/bom/bom-mapping)을 참고한다.

## 도입 예정

- 구조화 데이터를 조회하거나 마이그레이션할 때 Room과 KSP.
- Android 컴포넌트를 포함한 의존성 생명주기가 복잡해질 때 Hilt와 필요한 코드 생성 설정.
- 공식 HTTP API가 확정되면 Retrofit 및 OkHttp.
- 썸네일이나 앨범 이미지 소스가 정해지면 Coil과 필요한 네트워크 모듈.

각 라이브러리를 도입하는 단계에서 Kotlin 및 AGP 지원 범위를 확인하고 같은 Version Catalog에 기록한다.
