@echo off
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" -Restore
if errorlevel 1 (
    echo.
    echo [ERROR] Restore failed. See message above.
)
echo.
pause
