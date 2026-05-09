@echo off
chcp 65001 > nul
setlocal EnableDelayedExpansion

REM ============================================================
REM  Maker Project Agent - Git 초기 설정 스크립트
REM ============================================================
REM  G:\내 드라이브\maker\claude-code\maker-project-agent 안에서
REM  Git 저장소를 초기화하고 .gitignore를 만듭니다.
REM ============================================================

set "WORKDIR=G:\내 드라이브\maker\claude-code\maker-project-agent"

echo.
echo ========================================
echo  Git 저장소 초기 설정
echo ========================================
echo.
echo  대상 폴더: %WORKDIR%
echo.

REM ---- [1/5] Git 설치 확인 ----
echo [1/5] Git 설치 확인 중...
where git >nul 2>&1
if %errorLevel% neq 0 (
    echo.
    echo  [오류] Git이 설치되어 있지 않습니다.
    echo  https://git-scm.com/download/win 에서 설치 후 다시 실행해주세요.
    echo.
    pause
    exit /b 1
)
echo       OK

REM ---- [2/5] 작업 폴더 확인 ----
echo [2/5] 작업 폴더 확인 중...
if not exist "%WORKDIR%" (
    echo.
    echo  [오류] 작업 폴더를 찾을 수 없습니다:
    echo  %WORKDIR%
    echo.
    pause
    exit /b 1
)
cd /d "%WORKDIR%"
echo       OK

REM ---- [3/5] 기존 .git 폴더 확인 ----
echo [3/5] 기존 Git 저장소 확인 중...
if exist ".git" (
    echo.
    echo  [정보] 이미 Git 저장소로 초기화되어 있습니다.
    set /p "REINIT=  .gitignore만 다시 작성할까요? (Y/N): "
    if /i not "!REINIT!"=="Y" (
        echo  종료합니다.
        pause
        exit /b 0
    )
    set "SKIP_INIT=1"
) else (
    set "SKIP_INIT=0"
)

REM ---- [4/5] git init ----
if "!SKIP_INIT!"=="0" (
    echo [4/5] Git 저장소 초기화 중...
    git init -b main >nul 2>&1
    if %errorLevel% neq 0 (
        REM 구형 Git은 -b 옵션 없음
        git init >nul
        git checkout -b main >nul 2>&1
    )
    echo       OK ^(브랜치: main^)
) else (
    echo [4/5] Git init 건너뜀 ^(이미 초기화됨^)
)

REM ---- [5/5] .gitignore 작성 ----
echo [5/5] .gitignore 작성 중...
(
echo # Windows
echo Thumbs.db
echo desktop.ini
echo ~$*
echo.
echo # macOS
echo .DS_Store
echo.
echo # Google Drive
echo *.gdoc
echo *.gsheet
echo *.gslides
echo .tmp.driveupload/
echo .tmp.drivedownload/
echo.
echo # 에디터
echo .vscode/
echo .idea/
echo *.swp
echo *.swo
echo.
echo # 임시 파일
echo *.tmp
echo *.bak
echo *.log
) > .gitignore
echo       OK

REM ---- 안내 ----
echo.
echo ========================================
echo  Git 설정 완료
echo ========================================
echo.
echo  다음 명령으로 첫 커밋을 만드세요:
echo.
echo      cd "%WORKDIR%"
echo      git add .
echo      git commit -m "Initial commit: maker-project-agent skill"
echo.
echo  ※ Google Drive 동기화 환경에서 Git을 쓸 때 주의:
echo    - Drive는 .git 폴더 내부 파일도 동기화하려고 합니다.
echo    - 두 PC에서 동시에 작업하지 마세요 (충돌 위험).
echo    - 가능하면 한 PC에서만 git 작업, 다른 PC는 읽기 전용으로 사용.
echo    - 또는 GitHub 등 원격 저장소를 두고 push/pull로 동기화하는 것이 안전.
echo.
pause
endlocal
