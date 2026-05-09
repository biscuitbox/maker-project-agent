# 하드웨어 지식 베이스 (Pi/ESP32)

## 라즈베리파이

### Pi 5
- 27W USB-C PD 권장 (이전 어댑터로는 USB 주변기기 전류 부족 경고).
- PCIe 헤더 노출, 듀얼 카메라/디스플레이 커넥터.
- I/O가 RP1 칩 경유로 처리됨 → 일부 구형 GPIO 라이브러리 비호환.
- **GPIO는 `gpiozero` 또는 `lgpio` 사용. `RPi.GPIO`는 Pi 5에서 동작 안 하거나 권장 안 됨.**

### Pi 4
- 15W USB-C. C-to-C 케이블의 전원 협상 이슈로 일부 어댑터에서 부팅 안 됨(초기 리비전 한정).
- 발열 → 방열판/팬 권장. 케이스 선택 시 통풍 고려.

### Pi Zero 2W
- 저전력·소형. mini HDMI, micro USB OTG.
- GPIO 핀맵은 다른 모델과 동일.
- Wi-Fi 안테나가 PCB 일체형 → 금속 케이스 사용 시 신호 약화.

### Pi 공통 주의
- GPIO 3.3V 로직. 5V 신호 직결 시 SoC 손상 위험.
- 핀 번호 체계: BCM (GPIO 번호) vs BOARD (물리 핀 위치). 라이브러리·예제마다 다르므로 명시 필수.
- SD카드 수명: 잦은 로그·DB 쓰기로 마모. 대책: tmpfs로 `/var/log` 마운트, log2ram, 또는 USB SSD 부팅.
- 갑작스런 전원 차단 → SD카드 손상. UPS HAT 또는 read-only 루트 고려.
- HDMI 핫플러그 안 됨(부팅 시 연결 필요). headless 부팅 시 별도 설정.

## ESP32 계열

### ESP32 (오리지널, WROOM/WROVER)
- 듀얼 코어 Xtensa LX6, Wi-Fi + BT 클래식 + BLE.
- 자료가 가장 많음. 처음 배우기에 무난.
- WROVER는 PSRAM 추가 → 카메라(ESP32-CAM)에 활용.

### ESP32-S3
- 듀얼 코어, USB OTG 내장 (별도 USB-시리얼 칩 불필요).
- AI 가속 명령어(벡터 명령) 지원.
- **BLE만 지원, BT 클래식 없음.** 블루투스 스피커/HFP 같은 프로젝트엔 부적합.
- 카메라/디스플레이 프로젝트에 유리.

### ESP32-C3
- 단일 코어 RISC-V. 저렴하고 작음.
- BLE5만 (Wi-Fi + BLE).
- 단순 센서 노드, 저비용 양산용.

### ESP32-C6 / H2
- C6: Wi-Fi 6 + BLE5 + Thread + Zigbee.
- H2: BLE5 + Thread + Zigbee (Wi-Fi 없음).
- Matter 스마트홈 신규 프로젝트에 고려.

### ESP32 공통 함정
- **Strapping pins**: GPIO0, 2, 5, 12, 15. 부팅 시 외부 풀 저항이 걸려 있으면 부팅 모드가 바뀌어 부팅 실패 또는 펌웨어 진입 실패. 입력으로 쓰는 건 OK지만 부팅 시점에 강제 풀이 걸리지 않게.
- **GPIO 6–11**: 내장 SPI 플래시 연결. 절대 사용 금지.
- **ADC2**: Wi-Fi 사용 시 충돌. ADC1 채널만 사용 권장.
- **입력 전압**: 보드의 5V/VIN 핀은 USB 5V 통과. GPIO 로직은 3.3V.
- **부팅 메시지**: GPIO0이 LOW면 다운로드 모드 진입. 시리얼 어댑터 자동 RTS/DTR이 없는 경우 수동으로 BOOT 버튼.
- **Brown-out**: USB 전원이 부족하거나 케이블 저항이 높으면 부팅 시 무한 재시작. 양질의 케이블, 1A 이상 어댑터 사용.

## 인터페이스 호환성 (Pi ↔ ESP32 ↔ 센서)

### 전압 레벨
- 3.3V 센서: Pi/ESP32 모두 직결 OK.
- 5V 신호 → 3.3V 입력: 분압 저항(예: 10k+20k = 5V를 3.33V로) 또는 레벨시프터(TXS0108E, BSS138 양방향 모듈) 필수.
- 3.3V 신호 → 5V 입력: 대부분 OK (5V 디바이스가 3.3V를 HIGH로 인식). 단, 일부 5V CMOS는 2/3 Vcc=3.33V 이상이라 경계. 안전하려면 레벨시프터.

### I2C
- 풀업 저항 필요 (보통 4.7k–10k).
- 모듈에 풀업이 내장된 경우가 많음. 다중 모듈 연결 시 합성 풀업이 너무 강해질 수 있음(Rsum이 작아짐 → 신호 슬루 빨라지지만 전류 부담).
- 슬레이브 주소 충돌 주의. 같은 칩 두 개 쓰려면 하나는 주소 변경 핀 사용 또는 I2C 멀티플렉서(TCA9548A).
- 케이블 길이는 50cm 이내 권장. 길어지면 풀업 낮추거나 I2C 익스텐더(P82B96).

### SPI
- 핀 4개(MOSI, MISO, SCK, CS) + 디바이스마다 CS 추가.
- Pi는 보통 두 개의 SPI 버스(SPI0, SPI1) 사용 가능, 활성화 필요.
- ESP32는 임의 핀 배정 가능(IOMUX 핀이면 더 빠름).

### UART
- TX → RX 교차 연결. 같은 GND 필수.
- 보레이트 일치 (보통 115200).
- ESP32와 Pi 직결 시 둘 다 3.3V 로직이라 OK.

## 핀맵 자주 쓰이는 조합

### Raspberry Pi GPIO (BCM 번호)
- I2C: GPIO 2 (SDA), GPIO 3 (SCL)
- SPI0: GPIO 10 (MOSI), 9 (MISO), 11 (SCK), 8 (CE0), 7 (CE1)
- UART: GPIO 14 (TXD), 15 (RXD) — 시리얼 콘솔 비활성화 후 사용
- PWM 하드웨어: GPIO 12, 13, 18, 19

### ESP32 (오리지널) 권장 핀
- I2C 기본: GPIO 21 (SDA), 22 (SCL) — 변경 가능
- SPI VSPI: GPIO 23 (MOSI), 19 (MISO), 18 (SCK), 5 (CS)
- 입력 전용 (출력 불가): GPIO 34, 35, 36, 39
- 피해야 할 핀: GPIO 6–11(플래시), strapping pin은 부팅 시 floating 유지

## 자주 묻는 호환성 질문

**Q: Pi의 5V 핀에서 ESP32 전원 공급해도 되나?**
A: 가능. ESP32 모듈의 5V/VIN 핀에 연결. 단, Pi의 5V 출력 전류 한계 확인. ESP32-CAM처럼 Wi-Fi+카메라 동시 사용은 피크 600mA+ 가능.

**Q: 같은 USB 허브에 Pi와 ESP32 둘 다 연결하면?**
A: GND가 자동 공유돼서 신호선 직결 OK. 단, USB 전원이 부족하면 둘 다 불안정.

**Q: 5V 센서(예: HC-SR04)를 ESP32에 직결?**
A: VCC는 5V로 줘도 되지만 ECHO 출력은 5V → 분압 저항으로 3.3V로 낮춰야 함. TRIG는 ESP32 3.3V 출력으로도 트리거됨.

**Q: I2C 디바이스가 전혀 인식 안 됨.**
A: 체크 순서: (1) VCC/GND 정상, (2) SDA/SCL 핀 번호, (3) 풀업 저항, (4) `i2cdetect -y 1` (Pi) 또는 `Wire.beginTransmission` 스캔(ESP32)으로 주소 확인, (5) 케이블 길이/품질, (6) 두 디바이스 주소 충돌.
