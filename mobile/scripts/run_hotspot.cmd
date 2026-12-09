@echo off
setlocal
rem Runs the mobile app against the PC's local IPv4 address.
rem The recommended setup is the Windows mobile hotspot: the PC keeps the
rem fixed address 192.168.137.1 and the phone connects to that Wi-Fi.
rem PocketBase must be listening on 0.0.0.0:8090 (backend\scripts\serve.cmd).
rem
rem Usage: run_hotspot.cmd [device-id]
rem If no device is given, Flutter uses the only connected device.

set "DEVICE=%~1"

set "IP="
for /f "usebackq delims=" %%i in (`powershell -NoProfile -Command "$ips = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue; $ip = ($ips | Where-Object { $_.IPAddress -like '192.168.137.*' } | Select-Object -First 1).IPAddress; if (-not $ip) { $ip = ($ips | Where-Object { $_.InterfaceAlias -like 'Wi-Fi*' -and $_.IPAddress -notlike '169.254.*' } | Select-Object -First 1).IPAddress }; $ip"`) do set "IP=%%i"

if "%IP%"=="" (
  echo No se encontro una direccion IPv4 local.
  echo Activa el hotspot de Windows o conecta la PC a la red del telefono.
  exit /b 1
)

echo Servidor: http://%IP%:8090
powershell -NoProfile -Command "try { $r = Invoke-WebRequest 'http://%IP%:8090/api/health' -UseBasicParsing -TimeoutSec 5; if ($r.StatusCode -ne 200) { exit 1 } } catch { exit 1 }"
if errorlevel 1 (
  echo PocketBase no responde en http://%IP%:8090
  echo Inicia el backend con backend\scripts\serve.cmd
  exit /b 1
)

if "%DEVICE%"=="" (
  flutter run --dart-define=PB_URL=http://%IP%:8090
) else (
  flutter run -d "%DEVICE%" --dart-define=PB_URL=http://%IP%:8090
)
