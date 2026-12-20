@echo off
rem Starts a local web server for the game on port 8000 and opens it in the default browser.
rem Close this window (or press Ctrl+C) to stop the server.
cd /d "%~dp0"
where py >nul 2>nul
if %errorlevel%==0 (set PY=py -3) else (set PY=python)
%PY% --version >nul 2>nul || (echo Python 3 nije pronaden. Instalirajte ga s https://www.python.org/downloads/ & pause & exit /b 1)
start "" /min powershell -NoProfile -Command "Start-Sleep 2; Start-Process 'http://localhost:8000/'"
echo Igra: http://localhost:8000/  (zatvorite ovaj prozor za kraj)
%PY% -m http.server 8000 --bind 127.0.0.1
pause
