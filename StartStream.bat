@echo off
setlocal

:: --- 1. ADMIN CHECK ---
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Requesting Administrator privileges...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

:: --- 2. NEKOBOX HANDLING ---
echo [Checking NekoBox...]
tasklist /FI "IMAGENAME eq nekobox.exe" 2>NUL | find /I /N "nekobox.exe" >NUL
if %ERRORLEVEL%==0 goto NEKO_RUNNING
goto NEKO_NOT_RUNNING

:NEKO_RUNNING
echo - NekoBox is already running.
echo - Disabling VPN connection (neko-tun)...
:: Disables the specific adapter
netsh interface set interface "neko-tun" admin=disable >nul 2>&1
:: Kills the routing engine just in case
taskkill /F /IM sing-box.exe /T >nul 2>&1
goto CHECK_APPS

:NEKO_NOT_RUNNING
echo - NekoBox is NOT running. Launching it...
start "" ""
goto CHECK_APPS

:: --- 3. CHECK APPS & OPEN TWITCH ---
:CHECK_APPS
echo.
echo [Opening Twitch...]
start "" "https://dashboard.twitch.tv/u/"

echo.
echo [Checking & Launching Apps...]

:: -- Streamer.bot --
tasklist /FI "IMAGENAME eq Streamer.bot.exe" 2>NUL | find /I /N "Streamer.bot.exe" >NUL
if "%ERRORLEVEL%"=="0" (
    echo - Streamer.bot is already running. Skipping.
) else (
    echo - Launching Streamer.bot...
    cd /d "C:\Users\"
    start "" "Streamer.bot.exe"
)

:: -- OBS Studio --
tasklist /FI "IMAGENAME eq obs64.exe" 2>NUL | find /I /N "obs64.exe" >NUL
if "%ERRORLEVEL%"=="0" (
    echo - OBS Studio is already running. Skipping.
) else (
    echo - Launching OBS Studio...
    cd /d "C:\Program Files\obs-studio\bin\64bit\"
    start "" "obs64.exe"
)

:: -- VTube Studio --
tasklist /FI "IMAGENAME eq VTube Studio.exe" 2>NUL | find /I /N "VTube Studio.exe" >NUL
if "%ERRORLEVEL%"=="0" (
    echo - VTube Studio is already running. Skipping.
) else (
    echo - Launching VTube Studio...
    cd /d "C:\Program Files (x86)\Steam\steamapps\common\VTube Studio\"
    start /min "" "start_without_steam.bat"
)

:: -- AI Voice Changer --
:: Method: WMIC Command Line Search. 
:: We check all python.exe processes to see if any of them contain "MMVCServer" in their path.
:: This ignores your unfollow_checker.pyw entirely.
wmic process where "name='python.exe' and commandline like '%%MMSever%%'" get processid 2>nul | findstr [0-9] >nul
if "%ERRORLEVEL%"=="0" (
    echo - Voice Scrambler is already running. Skipping.
) else (
    echo - Launching...
    cd /d "C:\"
    start /min "" "start_hp.bat"
)

:: --- 4. CLEANUP ---
echo.
echo Done. Closing...
timeout /t 2 >nul
exit