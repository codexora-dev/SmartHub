# 프로젝트 구조

## 현재

```text
SmartHub/
├── .gitignore
├── .gitattributes
├── .vscode/
│   ├── extensions.json
│   ├── settings.json
│   └── tasks.json
├── scripts/
│   └── smarthub.ps1
├── README.md
├── build.gradle.kts
├── settings.gradle.kts
├── gradle.properties
├── gradlew
├── gradlew.bat
├── gradle/
│   ├── gradle-daemon-jvm.properties
│   ├── libs.versions.toml
│   └── wrapper/                 # Wrapper JAR 및 배포 설정
├── app/
│   ├── .gitignore
│   ├── build.gradle.kts
│   └── src/
│       ├── main/
│       │   ├── AndroidManifest.xml
│       │   ├── java/com/example/smarthub/
│       │   │   ├── MainActivity.kt
│       │   │   └── ui/theme/     # Color.kt, Theme.kt, Type.kt
│       │   ├── keepRules/
│       │   └── res/
│       ├── androidTest/         # 기기용 예제 테스트
│       └── test/                # JVM 예제 테스트
└── docs/
```

`local.properties`, `.idea/`, `.gradle/`, 빌드 산출물은 로컬에 생성된다.

## 기능별 패키지 계획

| 위치 | 후보 |
| --- | --- |
| `core/` | `common`, `designsystem`, `navigation`, `animation`, `gesture`, `network`, `permissions` |
| `feature/` | `onboarding`, `ambient`, `clock`, `dashboard`, `media`, `melon`, `youtube`, `assistant`, `weather`, `calendar`, `smarthome`, `alarm`, `timer`, `stopwatch`, `photoframe`, `routines`, `communication`, `quicksettings`, `settings` |
| `data/` | `local`, `remote`, `model`, `repository` |
| 패키지 루트 | `domain`, `service`, `launcher`, `receiver` |

패키지는 첫 Kotlin 파일이 생길 때 만든다. 기능 단위 테스트는 `src/test`에서 해당 소스의 패키지 경로를 따른다.
