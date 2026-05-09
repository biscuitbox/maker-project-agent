@echo off
chcp 65001 > nul
setlocal EnableDelayedExpansion

REM ============================================================
REM  Maker Project Agent - 심볼릭 링크 설치 스크립트
REM ============================================================
REM  원본:  G:\내 드라이브\maker\claude-code\maker-project-agent
REM  링크:  %USERPROFILE%\.claude\skills\maker-project-agent
REM ============================================================

set "SOURCE=G:\내 드라이브\maker\claude-code\maker-project-agent"
set "TARGET=%USERPROFILE%\.claude\skills\maker-project-agent"
set "SKILLS_DIR=%USERPROFILE%\.claude\skills"

echo.
echo ========================================
echo  Maker Project Agent 설치
echo ========================================
echo.
echo  원본 폴더: %SOURCE%
echo  링크 위치: %TARGET%
echo.

REM ---- [1/6] 관리자 권한 확인 ----
echo [1/6] 관리자 권한 확인 중...
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo.
    echo  [오류] 이 스크립트는 관리자 권한이 필요합니다.
    echo  파일을 마우스 우클릭 → "관리자 권한으로 실행"으로 다시 실행해주세요.
    echo.
    echo  ^(또는 Windows 11 개발자 모드를 켜면 일반 권한으로도 가능합니다:
    echo   설정 → 개인정보 및 보안 → 개발자용 → 개발자 모드 ON^)
    echo.
    pause
    exit /b 1
)
echo       OK

REM ---- [2/6] 원본 폴더 존재 확인 ----
echo [2/6] 원본 폴더 확인 중...
if not exist "%SOURCE%" (
    echo.
    echo  [오류] 원본 폴더를 찾을 수 없습니다:
    echo  %SOURCE%
    echo.
    echo  Google Drive 앱이 실행 중인지, G:\ 드라이브가 마운트되었는지 확인해주세요.
    echo.
    pause
    exit /b 1
)
echo       OK

REM ---- [3/6] SKILL.md 존재 및 읽기 가능 여부 확인 ----
echo [3/6] SKILL.md 파일 확인 중...
if not exist "%SOURCE%\SKILL.md" (
    echo.
    echo  [오류] SKILL.md 파일이 원본 폴더에 없습니다:
    echo  %SOURCE%\SKILL.md
    echo.
    pause
    exit /b 1
)

REM 실제로 읽기 시도 (스트리밍 모드에서 다운로드 트리거 + 접근성 검증)
type "%SOURCE%\SKILL.md" >nul 2>&1
if %errorLevel% neq 0 (
    echo.
    echo  [오류] SKILL.md를 읽을 수 없습니다.
    echo  Google Drive 동기화 상태를 확인해주세요.
    echo.
    pause
    exit /b 1
)
echo       OK

REM ---- [4/6] Google Drive 오프라인 사용 가능 상태 확인 ----
echo [4/6] Google Drive 오프라인 캐시 상태 확인 중...
powershell -NoProfile -Command "$f = Get-Item -LiteralPath '%SOURCE%\SKILL.md'; if ($f.Attributes.ToString() -match 'Offline|RecallOnDataAccess|RecallOnOpen') { exit 1 } else { exit 0 }" >nul 2>&1
if %errorLevel% neq 0 (
    echo.
    echo  [경고] 작업 폴더가 "스트리밍 전용" 상태입니다.
    echo         Claude Code가 스킬을 로드할 때 인터넷이 끊겨 있으면 실패할 수 있습니다.
    echo.
    echo  권장 조치:
    echo    1. 파일 탐색기에서 다음 폴더로 이동:
    echo       %SOURCE%
    echo    2. 폴더 우클릭 → "오프라인 액세스" → "사용 가능"으로 설정
    echo.
    set /p "CONTINUE=  그래도 계속 진행하시겠습니까? (Y/N): "
    if /i not "!CONTINUE!"=="Y" (
        echo  설치를 중단합니다.
        pause
        exit /b 1
    )
) else (
    echo       OK
)

REM ---- [5/6] .claude\skills 폴더 생성 ----
echo [5/6] Claude 스킬 폴더 준비 중...
if not exist "%SKILLS_DIR%" (
    mkdir "%SKILLS_DIR%"
    echo       %SKILLS_DIR% 생성됨
) else (
    echo       OK
)

REM ---- [6/6] 심볼릭 링크 생성 ----
echo [6/6] 심볼릭 링크 생성 중...
if exist "%TARGET%" (
    echo.
    echo  [경고] 같은 이름의 항목이 이미 존재합니다:
    echo  %TARGET%
    echo.
    set /p "OVERWRITE=  덮어쓰시겠습니까? (Y/N): "
    if /i not "!OVERWRITE!"=="Y" (
        echo  설치를 중단합니다.
        pause
        exit /b 1
    )
    REM 기존 링크/폴더 제거 (rmdir은 링크면 링크만, 폴더면 안전하게 비어있어야 함)
    rmdir "%TARGET%" 2>nul
    if exist "%TARGET%" (
        echo  [오류] 기존 항목을 제거할 수 없습니다. 수동으로 확인해주세요:
        echo  %TARGET%
        pause
        exit /b 1
    )
)

mklink /D "%TARGET%" "%SOURCE%" >nul
if %errorLevel% neq 0 (
    echo.
    echo  [오류] 심볼릭 링크 생성에 실패했습니다.
    pause
    exit /b 1
)
echo       OK

REM ---- 검증 ----
echo.
echo ========================================
echo  설치 완료
echo ========================================
echo.
echo  링크 확인:
dir "%SKILLS_DIR%" | findstr /C:"maker-project-agent"
echo.
echo  링크된 파일 목록:
dir /B "%TARGET%"
echo.
echo  Claude Code를 재시작하면 스킬이 로드됩니다.
echo  메이커 관련 질문을 하면 자동 호출되거나, /maker-project-agent 로 직접 호출 가능합니다.
echo.
pause
endlocal
