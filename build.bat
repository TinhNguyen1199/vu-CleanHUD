@echo off
:: ════════════════════════════════════════════
:: CleanHUD — Build Script
:: Compile WebUI folder → ui.vuic
:: Chạy mỗi khi sửa HTML/CSS/JS
:: ════════════════════════════════════════════

set MOD_DIR=%~dp0
set WEBUI_DIR=%MOD_DIR%WebUI
set OUTPUT=%MOD_DIR%ui.vuic

echo [CleanHUD] Building WebUI...
echo   Input:  %WEBUI_DIR%
echo   Output: %OUTPUT%
echo.

"%MOD_DIR%vuicc.exe" "%WEBUI_DIR%" "%OUTPUT%"

if %errorlevel% == 0 (
    echo.
    echo [OK] Build successful: ui.vuic
) else (
    echo.
    echo [ERROR] Build failed! Check errors above.
)

pause
