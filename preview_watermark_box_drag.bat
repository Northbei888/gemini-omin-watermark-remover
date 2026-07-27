@echo off
setlocal EnableExtensions
cd /d "%~dp0"

if "%~1"=="" (
  echo Drag one video file onto this BAT file to preview the watermark box.
  echo Supported sizes: 1280x720 and 720x1280.
  echo.
  pause
  exit /b 1
)

"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0process_watermark_drag.ps1" -Mode preview %*
echo.
pause
