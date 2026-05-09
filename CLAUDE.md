# CLAUDE.md — 스킬 유지보수·확장 가이드

> 이 문서는 **이 폴더(`maker-project-agent`)에서 Claude Code가 작업할 때**의 컨텍스트입니다.
> - 사용자 대화 시 동작 정의 → `SKILL.md`
> - 사용자용 설치/사용 가이드 → `README.md`
> - **개발자(유지보수·확장)용 문서 → 이 파일**

---

## 1. 이 스킬은 무엇인가

라즈베리파이(Pi)와 ESP32를 활용하는 **메이커 프로젝트의 PRD 작성부터 디버깅까지 멘토링**하는 Claude Code Skill입니다.

- **언어**: 한국어
- **응답 모드**: 초보자(상세·안전 강조) / 숙련자(간결·결론 우선) 이중 구조
- **타겟 환경**: 한국 (220V AC, 디바이스마트/엘레파츠 등 부품 공급)
- **절대 우선순위**: 안전 (고전압, 리튬 배터리, 단락, 모터 역기전력)

---

## 2. 폴더 구조 및 완성도

| 경로 | 상태 | 메모 |
|------|------|------|
| `SKILL.md` | ✅ | 스킬 진입점, 응답 모드·워크플로우 정의 |
| `README.md` | ✅ | 사용자용 설치·사용 가이드 |
| `references/prd-interview-guide.md` | ✅ | 7단계 PRD 인터뷰 프로토콜 |
| `references/hardware-knowledge.md` | ✅ | Pi/ESP32 하드웨어 지식베이스 |
| `references/safety-troubleshooting.md` | ✅ | 안전 규칙 + 증상별 디버깅 트리 |
| `references/communication-patterns.md` | ⏳ | MQTT/HTTP/ESP-NOW/BLE 비교 |
| `references/software-stack.md` | ⏳ | 언어/프레임워크 선택 가이드 |
| `references/project-templates.md` | ⏳ | 추천 프로젝트 아키텍처 |
| `references/korea-maker-context.md` | ⏳ | 한국 부품 공급/KC 인증 |
| `templates/prd-template.md` | ✅ | PRD 마크다운 템플릿 |
| `templates/bom-template.md` | ⏳ | 부품 목록 템플릿 |
| `templates/pinmap-template.md` | ⏳ | 핀맵 템플릿 |
| `scripts/` | ⏳ | `power-budget.py`, `pin-conflict-check.py` 추가 예정 |
| `examples/` | ⏳ | 완성 프로젝트 예시 |
| `install-skill-link.bat` | ✅ | Windows 심볼릭 링크 설치 |
| `init-git.bat` | ✅ | Git 저장소 초기화 |

---

## 3. 콘텐츠 작성 스타일 가이드

### 공통 규칙
- 한국어로 작성
- 구조: **비교표 → 실전 함정/주의사항 → 권장 접근법** 순서
- 안전 경고는 절대 생략 금지 (고전압, 리튬, 단락, 모터 역기전력 등)
- **데이터시트 값은 추측 금지** — 정확한 값은 "데이터시트 확인 필요"로 안내

### 코드 예시 작성 시
- **Pi (Python)**: `gpiozero` 또는 `lgpio` 사용 (Pi 5 호환). `RPi.GPIO`는 권장하지 않음
- **ESP32 (Arduino C++ / ESP-IDF / MicroPython)**: 시리얼 디버그 출력 포함
- 모든 예시는 **단계적 검증 가능 단위**로 분리:
  (a) 전원만 → (b) blink → (c) 센서 단독 → (d) 통신 단독 → (e) 통합

### 응답 모드 분리
- 초보자 모드: 전문용어 첫 등장 시 한 줄 풀이, 한 단계씩
- 숙련자 모드: 결론 → 코드 → 짧은 근거, 인삿말·과한 안전 경고 생략 (치명 위험만 한 줄)

---

## 4. 확장 절차

### 새 reference 파일 추가 시
1. `references/hardware-knowledge.md` 형식 참고 (비교표 + 함정 + 권장)
2. `SKILL.md`의 **"참조 자료 인덱스"** 섹션에 새 파일 등록
3. 위 표(이 문서의 §2)의 상태를 ⏳ → ✅로 갱신

### 새 template 추가 시
- 마크다운 표 형식 우선
- 필수/선택 항목을 명확히 표시
- 예시 행 1개 이상 포함

### 새 script 추가 시
- 단독 실행 가능 (`python scripts/foo.py`)
- 입력/출력 docstring 명시
- `README.md`의 스크립트 섹션 갱신

---

## 5. 설치 방법 (사용자 안내용 요약)

- **권장**: Windows 심볼릭 링크 — `install-skill-link.bat` 실행 (관리자 권한 또는 개발자 모드)
- **대체**: 폴더 복사 → `~/.claude/skills/maker-project-agent/`
- **위치**: 로컬 작업 폴더 `C:\Users\SM\project\maker-project-agent\` 에 둘 것 (Google Drive 동기화 사용 안 함, git/GitHub로 버전 관리)

---

## 6. 개별 메이커 프로젝트 폴더 위치 (규칙)

이 스킬은 **도구**이고, 실제 프로젝트는 **별도 폴더**에 둡니다. 도구·프로젝트 모두 `C:\Users\SM\project\` 하위 로컬 경로를 기본값으로 합니다 (Google Drive 사용 안 함).

```
C:\Users\SM\project\
├── maker-project-agent\             ← 이 스킬 (도구)
├── ai-time-machine-radio\           ← 실제 프로젝트
│   ├── .git\                        (각 프로젝트 독립 git 저장소, GitHub 원격 사용)
│   ├── CLAUDE.md                    (보드/언어/통신 컨텍스트)
│   ├── docs\ (prd.md, bom.md, pinmap.md)
│   ├── pi\
│   ├── esp32\
│   └── hardware\
├── smart-planter\
└── env-monitor\
```

규칙:
- 사용자가 새 메이커 프로젝트를 시작하면 슬러그(예: `smart-planter`) 폴더를 `C:\Users\SM\project\<슬러그>\` 로 만들고, 그 안에 `CLAUDE.md`·`docs/prd.md` 등을 배치한다.
- 각 프로젝트는 **독립된 git 저장소**로 운영하며 GitHub 원격을 사용한다 (Google Drive 동기화는 더 이상 사용하지 않음).
- 사용자가 다른 경로(예: Desktop)를 명시한 경우에만 그 경로를 따른다. 그 외에는 위 규칙이 기본값.
- 각 프로젝트의 `CLAUDE.md`에는 보드 모델, 언어, 통신 방식, 사용자 모드(초보자/숙련자)를 명시하여 매 대화에서 같은 질문이 반복되지 않도록 한다.

---

## 7. 알려진 한계 / 운영 방침

미완성 항목(⏳)은 **선제적으로 채우지 않습니다.** 실제 메이커 프로젝트를 진행하다가 필요해지는 시점에, 그 프로젝트에서 얻은 실제 사례·수치·함정을 바탕으로 추가합니다. 가상 시나리오로 추측해 채우는 것보다 실제 사용 맥락에서 나온 내용이 훨씬 정확하고 유용하기 때문입니다.

참고용 후보 목록 (필요해질 때 어떤 형식이 좋은지 떠올리는 용도):
- `templates/bom-template.md`, `templates/pinmap-template.md` — PRD 다음 단계 산출물
- `references/communication-patterns.md` — Pi+ESP32 조합에서 자주 묻는 주제
- `references/software-stack.md` — 언어·프레임워크 선택
- `scripts/power-budget.py`, `scripts/pin-conflict-check.py` — 배터리/핀 자동 검증
- `references/project-templates.md`, `references/korea-maker-context.md` — 보강 자료
