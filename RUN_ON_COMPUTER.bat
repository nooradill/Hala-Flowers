@echo off
setlocal
cd /d "%~dp0"
if exist "C:\src\flutter\bin\flutter.bat" set "PATH=C:\src\flutter\bin;%PATH%"
where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter SDK was not found. Add Flutter to PATH first.
  pause
  exit /b 1
)
echo Step 1: Preparing Hala Flowers...
echo Step 2: Downloading Flutter dependencies...
call flutter pub get
if errorlevel 1 goto failed
echo Step 3: Checking the SQLite files...
if not exist "web\sqlite3.wasm" goto sqlite_setup
goto run_bloom
:sqlite_setup
call dart run sqflite_common_ffi_web:setup
if errorlevel 1 goto failed
if not exist "web\sqlite3.wasm" goto failed
:run_bloom
echo Step 4: Starting Hala Flowers on this computer...
echo When Flutter prints that the app is being served, open:
echo http://127.0.0.1:8765
echo Keep this black window open. No phone or Android NDK is needed.
start "" /b powershell.exe -NoProfile -Command "$u='http://127.0.0.1:8765/'; for($i=0;$i -lt 180;$i++){try{$r=Invoke-WebRequest -Uri $u -UseBasicParsing -TimeoutSec 3;if($r.StatusCode -eq 200){Start-Process $u;break}}catch{};Start-Sleep -Seconds 2}"
call flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8765
if errorlevel 1 goto failed
pause
exit /b 0
:failed
echo.
echo Setup or run failed. Send a screenshot of the first error above.
pause
exit /b 1
