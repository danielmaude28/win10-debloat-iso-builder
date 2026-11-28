@echo off
rem Dijalankan otomatis oleh Windows Setup setelah instalasi selesai.

rem Rencana daya: High Performance (aktifkan skema bawaan, lalu set sebagai aktif)
powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
if errorlevel 1 (
    powercfg /duplicatescheme 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
    powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
)
rem Layar dan sleep tidak mati otomatis saat dicolok listrik
powercfg /change monitor-timeout-ac 0
powercfg /change standby-timeout-ac 0
powercfg /change disk-timeout-ac 0

rem Pasang Chrome (installer sudah ada di dalam ISO, tidak butuh internet)
if exist "%~dp0ChromeSetup.exe" (
    start /wait "" "%~dp0ChromeSetup.exe" /silent /install
)

rem Pasang driver tambahan yang ada di folder C:\Drivers (jika ada)
if exist "C:\Drivers" (
    pnputil /add-driver "C:\Drivers\*.inf" /subdirs /install
)
exit /b 0
