@echo off
setlocal
set "PB_EXE=%~dp0..\pocketbase.exe"
set "PB_DIR=%~dp0..\pb_data"
set "PB_HOOKS=%~dp0..\pb_hooks"
set "PB_MIGRATIONS=%~dp0..\pb_migrations"

if not exist "%PB_EXE%" (
  echo PocketBase executable not found: %PB_EXE%
  echo Download PocketBase 0.41.1 and place it in backend\pocketbase.exe
  exit /b 1
)

"%PB_EXE%" serve --http=127.0.0.1:8090 --dir="%PB_DIR%" --hooksDir="%PB_HOOKS%" --migrationsDir="%PB_MIGRATIONS%"
