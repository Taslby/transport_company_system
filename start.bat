@echo off
setlocal

cd /d "%~dp0"

set "FLUTTER_BIN=%CD%\.flutter-sdk\bin\flutter.bat"
set "LOCAL_URL=http://127.0.0.1:8080"

if not exist "%FLUTTER_BIN%" (
  echo Flutter SDK not found at:
  echo %FLUTTER_BIN%
  echo.
  echo Make sure the .flutter-sdk folder exists in this project.
  pause
  exit /b 1
)

set "PATH=C:\Program Files\Git\cmd;%PATH%"

echo Starting Transport Company System on %LOCAL_URL%
echo.
echo A new server window will open. Keep it open while using the site.
echo.

start "Transport Company System Server" cmd /k ""%FLUTTER_BIN%" run -d web-server --web-hostname 127.0.0.1 --web-port 8080"

echo Waiting for the local server to start...
timeout /t 12 /nobreak >nul

start "" "%LOCAL_URL%"

endlocal
