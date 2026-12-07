@echo off
chcp 65001 >nul
echo ==========================================
echo   Nagatomo Home - WEB Public Sync
echo ==========================================
echo.

:: スクリプト自身のフォルダ（00_ツール\renovation-comparer）へ移動
cd /d "%~dp0"

:: [安全ロック1] 自フォルダ内の customers フォルダが存在するか確認
if not exist "customers" (
    echo [ERROR] The "customers" folder does not exist!
    echo Sync has been aborted to protect your online data.
    echo.
    pause
    exit /b
)

:: [安全ロック2] customers フォルダが空でないか確認
dir /b /a "customers" 2>nul | findstr "^" >nul
if %errorlevel% neq 0 (
    echo [ERROR] The "customers" folder is empty!
    echo Sync has been aborted to protect your online data from deletion.
    echo.
    pause
    exit /b
)

:: [1/3] ローカル正本から最新の Flowプロンプトジェネレーター.html を同期コピー
echo [1/3] Syncing latest Flowプロンプトジェネレーター.html...
set "FLOW_SRC=..\..\03_SNS・広告・動画台本\Flowプロンプトジェネレーター.html"
if exist "%FLOW_SRC%" (
    copy /y "%FLOW_SRC%" "Flowプロンプトジェネレーター.html" >nul
    if %errorlevel% EQU 0 (
        echo   OK: Flowプロンプトジェネレーター.html updated.
    ) else (
        echo   [WARN] Failed to copy Flowプロンプトジェネレーター.html.
    )
) else (
    echo   [WARN] Master Flowプロンプトジェネレーター.html not found. Skipped.
)

:: [2/3] Gitリポジトリ状態の確認
echo [2/3] Checking repository status...
git rev-parse --is-inside-work-tree >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] This directory is not a Git repository.
    pause
    exit /b
)

:: [3/3] GitHub（vr-viewer.git）へアップロード
echo [3/3] Uploading to GitHub...
git add .
git commit -m "Auto sync: %date% %time%"
git pull origin main --no-edit
git push

if %errorlevel% EQU 0 (
    echo.
    echo ==========================================
    echo   SUCCESS: Upload to GitHub completed!
    echo ==========================================
) else (
    echo.
    echo [ERROR] Sync failed. Please check internet or login status.
)
echo.
pause
