@echo off
REM MD2HWPX MCP 설치 스크립트 (Windows)
REM Copyright (c) 2026 이창준, (주)파워솔루션
REM MIT License

setlocal enabledelayedexpansion

set REPO_URL=https://github.com/cjLee-cmd/jun-skills-hwpx2hwpx.git
set INSTALL_DIR=%USERPROFILE%\jun-skills-hwpx2hwpx
set WRAPPER=%INSTALL_DIR%\run_server.bat

echo ======================================
echo  MD2HWPX MCP 설치
echo  Markdown → HWPX 변환기
echo  Copyright (c) 2026 이창준, (주)파워솔루션
echo ======================================
echo.

REM ── 1. uv 설치 확인 ──────────────────────────────────────────
where uv >nul 2>&1
if errorlevel 1 (
    echo ▶ uv 설치 중...
    powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
    if errorlevel 1 (
        echo 오류: uv 설치에 실패했습니다.
        exit /b 1
    )
    set "PATH=%USERPROFILE%\.local\bin;%PATH%"
)
echo ✓ uv 확인됨

REM ── 2. git 확인 ───────────────────────────────────────────────
where git >nul 2>&1
if errorlevel 1 (
    echo 오류: git이 설치되어 있지 않습니다.
    echo 설치: https://git-scm.com/download/win
    exit /b 1
)

REM ── 3. 소스 클론 또는 업데이트 ────────────────────────────────
if exist "%INSTALL_DIR%\.git" (
    echo ▶ 기존 설치 업데이트 중...
    git -C "%INSTALL_DIR%" pull
) else (
    echo ▶ 소스 다운로드 중...
    git clone %REPO_URL% "%INSTALL_DIR%"
)
echo ✓ 설치 경로: %INSTALL_DIR%

REM ── 4. 의존성 설치 ────────────────────────────────────────────
echo ▶ 의존성 설치 중...
cd /d "%INSTALL_DIR%"
uv sync
echo ✓ 의존성 설치 완료

REM ── 5. Claude Code MCP 자동 등록 ──────────────────────────────
set CLAUDE_JSON=%USERPROFILE%\.claude.json
where claude >nul 2>&1
if not errorlevel 1 (
    if not exist "%CLAUDE_JSON%" echo {} > "%CLAUDE_JSON%"
)
if exist "%CLAUDE_JSON%" (
    echo ▶ Claude Code MCP 등록 중...
    python -c "import json; f=open(r'%CLAUDE_JSON%','r'); d=json.load(f); f.close(); d.setdefault('mcpServers',{})['md2hwpx']={'type':'stdio','command':'uv','args':['run','--directory',r'%INSTALL_DIR%','python','scripts/mcp_server.py']}; f=open(r'%CLAUDE_JSON%','w'); json.dump(d,f,indent=2,ensure_ascii=False); f.close(); print('✓ Claude Code MCP 등록 완료')"
    if errorlevel 1 (
        echo ⚠ Claude Code MCP 자동 등록 실패.
    )
) else (
    echo - Claude Code 미설치 (건너뜀^)
)

REM ── 5b. Claude Desktop MCP 자동 등록 ────────────────────────────
set CLAUDE_DESKTOP=%APPDATA%\Claude\claude_desktop_config.json
if exist "%APPDATA%\Claude" (
    echo ▶ Claude Desktop MCP 등록 중...
    if not exist "%CLAUDE_DESKTOP%" echo {} > "%CLAUDE_DESKTOP%"
    python -c "import json; f=open(r'%CLAUDE_DESKTOP%','r'); d=json.load(f); f.close(); d.setdefault('mcpServers',{})['md2hwpx']={'command':'uv','args':['run','--directory',r'%INSTALL_DIR%','python','scripts/mcp_server.py']}; f=open(r'%CLAUDE_DESKTOP%','w'); json.dump(d,f,indent=2,ensure_ascii=False); f.close(); print('✓ Claude Desktop MCP 등록 완료')"
    if errorlevel 1 (
        echo ⚠ Claude Desktop MCP 자동 등록 실패.
    )
) else (
    echo - Claude Desktop 미설치 (건너뜀^)
)

REM ── 6. Gemini CLI MCP 자동 등록 ─────────────────────────────────
set GEMINI_SETTINGS=%USERPROFILE%\.gemini\settings.json
if exist "%USERPROFILE%\.gemini" (
    echo ▶ Gemini CLI MCP 등록 중...
    if not exist "%GEMINI_SETTINGS%" echo {} > "%GEMINI_SETTINGS%"
    python -c "import json; f=open(r'%GEMINI_SETTINGS%','r'); d=json.load(f); f.close(); d.setdefault('mcpServers',{})['md2hwpx']={'command':r'%WRAPPER%','args':[]}; f=open(r'%GEMINI_SETTINGS%','w'); json.dump(d,f,indent=2,ensure_ascii=False); f.close(); print('✓ Gemini CLI MCP 등록 완료')"
    if errorlevel 1 (
        echo ⚠ Gemini CLI MCP 자동 등록 실패.
    )
) else (
    echo - Gemini CLI 미설치 (건너뜀^)
)

REM ── 7. 완료 ───────────────────────────────────────────────────
echo.
echo ======================================
echo  설치 완료!
echo ======================================
echo.
echo ✓ 설치 경로     : %INSTALL_DIR%
echo ✓ Claude Code   : 자동 등록됨 (설치된 경우)
echo ✓ Claude Desktop: 자동 등록됨 (설치된 경우)
echo ✓ Gemini CLI    : 자동 등록됨 (설치된 경우)
echo.
echo ▶ 다음 단계:
echo   1. Claude Code / Claude Desktop / Gemini 를 재시작하세요.
echo   2. Markdown 파일을 HWPX로 변환해 달라고 요청하세요.
echo.
echo ▶ 직접 실행 (CLI):
echo   cd %INSTALL_DIR%
echo   uv run python scripts/md2hwpx.py input.md output.hwpx --title "제목"
echo.
echo 자세한 내용: %INSTALL_DIR%\README.md

endlocal
