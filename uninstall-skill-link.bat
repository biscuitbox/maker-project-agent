@echo off
chcp 65001 > nul
setlocal EnableDelayedExpansion

REM ============================================================
REM  Maker Project Agent - 심볼릭 링크 제거 스크립트
REM ============================================================
REM  이 스크립트는 ~/.claude/skills/ 안의 링크만 제거합니다.
REM  원본 (C:\Users\SM\project\maker-project-agent)은 절대 건드리지 않습니다.
REM ============================================================

set "TARGET=%USERPROFILE%\.claude\skills\maker-project-agent"

echo.
echo ========================================
echo  Maker Project Agent 링크 제거
echo ========================================
echo.
echo  제거 대상: %TARGET%
echo.
echo  ※ 이 스크립트는 심볼릭 링크만 제거하며,
echo    원본 폴더 (C:\Users\SM\project\maker-project-agent)는
echo    그대로 유지됩니다.
echo.

REM ---- [1/3] 대상 존재 확인 ----
echo [1/3] 대상 항목 확인 중...
if not exist "%TARGET%" (
    echo.
    echo  [정보] 제거할 링크가 없습니다. 이미 제거되었거나 설치된 적이 없습니다.
    echo.
    pause
    exit /b 0
)

REM ---- [2/3] 심볼릭 링크인지 검증 (원본 폴더 실수 삭제 방지) ----
echo [2/3] 심볼릭 링크 여부 검증 중...
set "IS_LINK=0"
for /f "delims=" %%A in ('powershell -NoProfile -Command "$item = Get-Item -LiteralPath '%TARGET%' -Force; if ($item.LinkType -eq 'SymbolicLink' -or $item.LinkType -eq 'Junction') { 'LINK' } else { 'REAL' }"') do set "ITEM_TYPE=%%A"

if /i "!ITEM_TYPE!"=="LINK" (
    echo       OK ^(심볼릭 링크 확인됨^)
) else (
    echo.
    echo  [중단] %TARGET%
    echo         이 항목은 심볼릭 링크가 아니라 실제 폴더입니다.
    echo         실수로 원본을 삭제하는 것을 방지하기 위해 자동 제거를 중단합니다.
    echo.
    echo  실제 폴더라면, 안의 내용을 백업한 후 수동으로 삭제해주세요.
    echo.
    pause
    exit /b 1
)

REM ---- [3/3] 링크 제거 ----
echo [3/3] 링크 제거 중...
set /p "CONFIRM=  정말 제거하시겠습니까? (Y/N): "
if /i not "!CONFIRM!"=="Y" (
    echo  취소되었습니다.
    pause
    exit /b 0
)

rmdir "%TARGET%"
if exist "%TARGET%" (
    echo.
    echo  [오류] 링크 제거에 실패했습니다. 관리자 권한으로 다시 실행해보세요.
    pause
    exit /b 1
)

echo       OK
echo.
echo ========================================
echo  제거 완료
echo ========================================
echo.
echo  원본 폴더는 그대로 유지됩니다:
echo  C:\Users\SM\project\maker-project-agent
echo.
pause
endlocal
