# 디데이 위젯 (iOS)

SwiftUI + WidgetKit으로 만든 디데이 앱. 앱에서 디데이를 등록하면 홈 화면 / 잠금 화면 위젯에 남은 날이 표시됩니다.

## 기능
- 디데이 추가 · 편집 · 삭제 · 순서 변경
- 계산 방식 2가지
  - **디데이**: `D-12` → `D-Day` → `D+3`
  - **기념일**: 시작일을 1일로 계산 (`100일`)
- **매년 반복** (생일 등): 다가오는 날짜로 자동 계산, 2/29는 평년에 3/1로 처리
- 이모지 12종, 그라데이션 색상 6종
- 위젯: 홈 화면 소형/중형, 잠금 화면 원형/사각형/인라인
- 위젯 길게 눌러 **편집** → 표시할 디데이 선택 (App Intents)
- 매일 자정에 숫자 자동 갱신

## 실행 방법 (Mac)
요구사항: Xcode 15 이상, iOS 17 이상

```bash
brew install xcodegen
cd DDay
xcodegen generate
open DDay.xcodeproj
```

1. Xcode에서 `DDay`, `DDayWidget` 두 타깃 모두 **Signing & Capabilities → Team** 선택
2. 번들 ID / App Group이 이미 사용 중이라는 에러가 나면 아래 3곳의 `com.example`를 본인 것으로 바꾸기
   - `project.yml` (번들 ID, App Group 2군데)
   - `Shared/DDayStore.swift` 의 `appGroupID`
3. 실행 → 디데이 추가 → 홈 화면 길게 누르기 → `+` → "디데이" 위젯 추가

## 구조
```
DDay/
├── project.yml              # XcodeGen 설정 (앱 + 위젯 타깃, App Group)
├── Shared/                  # 앱·위젯 공용
│   ├── DDayEvent.swift      # 모델, 계산 방식, 색상 테마
│   ├── DDayCalculator.swift # D-N 계산 로직
│   └── DDayStore.swift      # App Group UserDefaults 저장 + 위젯 갱신
├── App/                     # 앱 UI
│   ├── DDayApp.swift
│   ├── EventsModel.swift
│   ├── EventListView.swift
│   └── EventEditorView.swift
└── Widget/                  # 위젯 익스텐션
    ├── DDayWidget.swift     # 타임라인, 위젯 뷰, 번들
    └── SelectDDayIntent.swift # 위젯에서 디데이 선택
```
