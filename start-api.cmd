@echo off
rem Starts the database (if needed), then the Flask API on http://127.0.0.1:8081 (reads .env automatically).
cd /d "%~dp0"
call :startdb
".venv\Scripts\python.exe" -m waitress --host=127.0.0.1 --port=8081 --threads=4 --call flask_backend:create_app
pause
exit /b

:startdb
rem Starts the project's own PostgreSQL server (port 5433) when this computer has one and it is not running.
set "PGDATA_DIR="
if exist "%USERPROFILE%\kawader_pg\data\PG_VERSION" set "PGDATA_DIR=%USERPROFILE%\kawader_pg\data"
if exist "C:\kawader_pg\data\PG_VERSION" set "PGDATA_DIR=C:\kawader_pg\data"
if not defined PGDATA_DIR exit /b
set /p PGVER=<"%PGDATA_DIR%\PG_VERSION"
set "PGBIN=C:\Program Files\PostgreSQL\%PGVER%\bin"
"%PGBIN%\pg_isready.exe" -h 127.0.0.1 -p 5433 >nul 2>&1 && exit /b
echo Starting the database...
rem Hidden separate window, so closing the API window does not stop the database.
powershell -NoProfile -Command "Start-Process -WindowStyle Hidden -FilePath '%PGBIN%\pg_ctl.exe' -ArgumentList '-D \"%PGDATA_DIR%\" -o \"-p 5433\" -l \"%PGDATA_DIR%\..\server.log\" start'"
for /l %%i in (1,1,30) do (
  "%PGBIN%\pg_isready.exe" -h 127.0.0.1 -p 5433 >nul 2>&1 && exit /b
  ping -n 2 127.0.0.1 >nul
)
echo The database did not start. See %PGDATA_DIR%\..\server.log
exit /b
