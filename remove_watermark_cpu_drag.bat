@echo off
setlocal EnableExtensions
cd /d "%~dp0"

if "%~1"=="" (
  echo Drag one or more 1280x720 or 720x1280 video files onto this BAT file.
  echo Supported sizes: 1280x720 and 720x1280.
  echo.
  pause
  exit /b 1
)

"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0process_watermark_drag.ps1" -Mode cpu %*
echo.
pause
