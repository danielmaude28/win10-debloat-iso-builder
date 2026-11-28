@echo off
rem Dijalankan otomatis oleh Windows Setup setelah instalasi selesai.
if exist "%~dp0ChromeSetup.exe" (
    start /wait "" "%~dp0ChromeSetup.exe" /silent /install
)
rem Pasang driver tambahan yang ada di folder drivers (jika disalin ke C:\Drivers)
if exist "C:\Drivers" (
    pnputil /add-driver "C:\Drivers\*.inf" /subdirs /install
)
exit /b 0
