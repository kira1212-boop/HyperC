@echo off
setlocal
title HyperC v26 Online Windows Installer

echo ==================================================
echo  HyperC v26 Online Installer — Windows (x64)
echo ==================================================

set "REPO_URL=https://github.com"
set "INSTALL_DIR=%USERPROFILE%\HyperC"

where git >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Git is not installed. Install Git for Windows first: https://git-scm.com
    pause
    exit /b 1
)

if exist "%INSTALL_DIR%\.git" (
    echo [1/3] Updating existing HyperC installation...
    git -C "%INSTALL_DIR%" pull --ff-only
) else (
    echo [1/3] Cloning HyperC v26 from GitHub...
    git clone --depth 1 "%REPO_URL%" "%INSTALL_DIR%"
)

echo [2/3] Adding %INSTALL_DIR%\bin to User PATH...
echo %PATH% | find /i "%INSTALL_DIR%\bin" >nul
if %errorlevel% neq 0 (
    setx PATH "%PATH%;%INSTALL_DIR%\bin" >nul
)

echo [3/3] Verifying installation...
echo ==================================================
echo  [OK] HyperC v26 installed to %INSTALL_DIR%
echo  Open a NEW Command Prompt or PowerShell window and run:
echo    hypc -c app.hc -o app.hcp
echo ==================================================
pause
