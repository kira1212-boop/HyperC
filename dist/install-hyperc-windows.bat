@echo off
echo [HyperC v26 Windows Installer] Installing to %USERPROFILE%\HyperC...
set "HDIR=%USERPROFILE%\HyperC"
if not exist "%HDIR%" git clone --depth 1 https://github.com "%HDIR%"
setx PATH "%PATH%;%HDIR%\bin" >nul
echo [OK] HyperC v26 installed on Windows! Open a new terminal and run: hypc -c app.hc -o app.hcp
pause
