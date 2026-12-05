@echo off
setlocal EnableExtensions
:: G7 Saat (Ad Hoc, Team C8NYQF627W) iPhone yukleyici. Loop'a dokunmaz (ayri bundle ID).
::   G7_Yukle.bat "G7Saat.ipa"
:: Loop_Yukle.bat ile ayni kopru: zamanlanmis gorev "ScrubBots iPhone Kopru" + WSL ideviceinstaller (xtool degil).
set "TASK=ScrubBots iPhone Kopru"
set "IPHONE=00008140-000A75D93C9B801C"
set "ID=com.C8NYQF627W.g7saat"
if "%~1"=="" (echo Kullanim: G7_Yukle.bat "G7Saat.ipa" & goto :fail)
if not exist "%~f1" (echo HATA: dosya yok: %~f1 & goto :fail)

tasklist | findstr /i "AppleMobileDeviceProcess" >nul || (echo HATA: Apple Devices uygulamasi acik degil. & goto :fail)
schtasks /query /tn "%TASK%" >nul 2>&1 || (echo HATA: kopru gorevi yok. & goto :fail)
wsl -d Ubuntu -- true >nul 2>&1
set "HOSTIP="
for /f "usebackq delims=" %%h in (`powershell -NoProfile -Command "(Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -like 'vEthernet (WSL*' } | Select-Object -First 1).IPAddress"`) do set "HOSTIP=%%h"
if not defined HOSTIP (echo HATA: WSL ag adresi yok. & goto :fail)
netstat -an | findstr /c:"%HOSTIP%:27015" | findstr /i "LISTEN" >nul || schtasks /run /tn "%TASK%" >nul 2>&1
set /a N=0
:bekle
netstat -an | findstr /c:"%HOSTIP%:27015" | findstr /i "LISTEN" >nul && goto :hazir
set /a N+=1
if %N% geq 20 (echo HATA: kopru dinlemiyor. & goto :fail)
timeout /t 1 /nobreak >nul
goto :bekle
:hazir
set "MUX=USBMUXD_SOCKET_ADDRESS=%HOSTIP%:27015"
for /f "usebackq delims=" %%p in (`wsl -d Ubuntu -- wslpath -a "%~f1"`) do set "LIPA=%%p"
wsl -d Ubuntu -- env %MUX% idevice_id -l | findstr /c:"%IPHONE%" >nul || (echo HATA: iPhone gorunmedi - kilit acik ve guvenilir olmali. & goto :fail)

echo G7 Saat yuklenecek: %ID%. Loop ve diger uygulamalara dokunulmaz.
set "ONAY="
set /p "ONAY=Devam icin EVET yaz: "
if not "%ONAY%"=="EVET" (echo Iptal. & goto :fail)
wsl -d Ubuntu -- env %MUX% ideviceinstaller -u %IPHONE% install "%LIPA%" || (echo HATA: yukleme basarisiz. & goto :fail)
wsl -d Ubuntu -- env %MUX% ideviceinstaller -u %IPHONE% list --user -b %ID%
echo Bitti.
pause
exit /b 0
:fail
pause
exit /b 1
