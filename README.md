# Pi/ESP32 Maker Agent (Claude Code Skill)

라즈베리파이와 ESP32를 활용한 메이커 프로젝트의 PRD 작성, 회로 설계, 펌웨어/소프트웨어 작성, 디버깅을 돕는 Claude Code 스킬입니다.

## 설치

이 폴더 전체를 다음 위치에 복사하세요:

- **개인용 (모든 프로젝트에서 사용)**: `~/.claude/skills/maker-project-agent/`
- **프로젝트 전용 (repo에 커밋)**: `<project>/.claude/skills/maker-project-agent/`

설치 후 Claude Code에서 `/maker-project-agent`로 직접 호출하거나, 메이커 관련 질문을 하면 자동으로 트리거됩니다.

## 폴더 구조

```
maker-project-agent/
├── SKILL.md                          ← 메인 진입점 (lean, ~600줄)
├── README.md                         ← 이 파일
├── references/                       ← Claude가 필요시 읽음
│   ├── prd-interview-guide.md        ✓ 완성
│   ├── hardware-knowledge.md         ✓ 완성
│   ├── safety-troubleshooting.md     ✓ 완성
│   ├── communication-patterns.md     ⏳ 직접 채우거나 추가 요청
│   ├── software-stack.md             ⏳ 직접 채우거나 추가 요청
│   ├── korea-maker-context.md        ⏳ 직접 채우거나 추가 요청
│   └── project-templates.md          ⏳ 직접 채우거나 추가 요청
├── templates/
│   ├── prd-template.md               ✓ 완성
│   ├── bom-template.md               ⏳ 직접 채우거나 추가 요청
│   └── pinmap-template.md            ⏳ 직접 채우거나 추가 요청
├── scripts/                          ← (선택) deterministic 유틸
│   ├── power-budget.py               ⏳ 직접 작성 또는 추가 요청
│   └── pin-conflict-check.py         ⏳ 직접 작성 또는 추가 요청
└── examples/                         ← (선택) 완성된 PRD 예시
    └── smart-planter-prd.md          ⏳ 첫 프로젝트 완성 후 여기에 백업
```

## 진행 중인 메이커 프로젝트의 권장 구조

이 스킬과 별개로, 실제 메이커 프로젝트의 repo는 다음과 같이 구성하면 좋습니다:

```
my-smart-planter/
├── CLAUDE.md                         ← 프로젝트 컨텍스트 (보드, 진행 단계, PRD 위치)
├── docs/
│   ├── prd.md                        ← 에이전트가 만든 PRD 결과
│   ├── bom.md                        ← 부품 목록
│   └── pinmap.md                     ← 핀 연결 표
├── pi/
│   ├── server.py
│   ├── requirements.txt
│   └── systemd/
│       └── planter.service
├── esp32/
│   ├── platformio.ini
│   └── src/
│       └── main.cpp
└── hardware/
    ├── schematics/                   ← Fritzing/KiCad 파일
    └── enclosure/                    ← 3D 프린팅 STL
```

### CLAUDE.md 예시 (프로젝트 루트)

```markdown
# 프로젝트: 베란다 화분 모니터

이 repo는 ESP32 + Pi로 베란다 화분 4개의 토양 수분을 모니터링하는 프로젝트입니다.

## 현재 상태
- 단계: v0.5 진행 중
- 보드: ESP32-WROOM-32 (4개 노드), Raspberry Pi 4 (게이트웨이)

## 주요 파일
- PRD: `docs/prd.md`
- 부품 목록: `docs/bom.md`
- 핀맵: `docs/pinmap.md`

## 작업 시 참고
- 메이커 관련 작업은 `maker-project-agent` 스킬을 사용해주세요.
- 새로운 기능 추가 시 PRD의 MUST/SHOULD 분류부터 검토해주세요.
- 코드 변경 시 PRD 부록 B에 변경 이력 추가.
```

## 필요 시 추가할 파일 (실제 프로젝트 진행하며 채움)

미완성(⏳) 항목은 선제적으로 채우지 않습니다. 메이커 프로젝트를 실제로 진행하다가 필요해지는 시점에, 그 프로젝트의 실제 사례·수치·함정을 바탕으로 추가합니다. 아래는 어떤 형식·범위로 채우면 좋을지 떠올리는 후보 목록입니다.

### references/
- **communication-patterns.md** — MQTT/HTTP/ESP-NOW/BLE 비교표, 코드 스니펫
- **software-stack.md** — Pi(Python/Node-RED/HA), ESP32(Arduino/IDF/MicroPython) 선택 가이드
- **project-templates.md** — 자주 만드는 프로젝트(스마트화분, 환경모니터, 데이터로거)의 추천 아키텍처
- **korea-maker-context.md** — 디바이스마트/엘레파츠/아이씨뱅큐 비교, KC 인증, 220V 환경

### templates/
- **bom-template.md** — 부품 목록 표 형식
- **pinmap-template.md** — Pi/ESP32 핀-부품 연결 표 형식

### scripts/
- **power-budget.py** — 입력: 부품별 동작/슬립 전류 + 듀티사이클. 출력: 평균 전류, 배터리 수명 추정.
- **pin-conflict-check.py** — 입력: 사용 핀 목록. 출력: strapping pin/ADC2 Wi-Fi 충돌/플래시 핀(6-11) 경고.

### examples/
실제로 완성한 프로젝트의 PRD를 여기에 백업해두면, 다음 프로젝트 시작 시 Claude가 참고해서 더 나은 인터뷰를 할 수 있습니다.

## 사용 시 팁

1. **새 프로젝트 시작**: "Pi와 ESP32로 X를 만들고 싶어" → 자동으로 PRD 인터뷰 진입.
2. **진행 중 디버깅**: "ESP32가 부팅 후 재시작을 반복해" → safety-troubleshooting.md를 참조해 진단 트리 적용.
3. **부품 결정**: "토양 수분 센서 추천해줘" → hardware-knowledge.md + (있으면) korea-maker-context.md 참조.
4. **PRD 변경**: 이미 PRD가 있는 상태에서 "X 기능 추가하자" → 해당 섹션 갱신 + 부록 B에 이력 추가.

## 추가 개발 / 보완

- 이 스킬을 사용하다가 막히는 패턴이 있으면 references에 새 파일을 추가하세요.
- SKILL.md의 `description`은 트리거 정확도에 직결됩니다. 너무 좁으면 호출 안 됨, 너무 넓으면 엉뚱한 상황에 호출됨. 사용 패턴에 맞게 조정.
- references 파일이 너무 커지면 (1500줄+) 다시 분할 고려.
