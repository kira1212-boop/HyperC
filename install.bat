@echo off
setlocal
set "GH_HOST=github.com"
set "GH_USER=kira1212-boop"
set "GH_REPO=HyperC"
set "REPO_URL=https://%GH_HOST%/%GH_USER%/%GH_REPO%.git"
set "INSTALL_DIR=%USERPROFILE%\HyperC"

if exist "%INSTALL_DIR%\.git" (
    git -C "%INSTALL_DIR%" remote set-url origin "%REPO_URL%"
    git -C "%INSTALL_DIR%" pull --ff-only
) else (
    git clone --depth 1 "%REPO_URL%" "%INSTALL_DIR%"
)
setx PATH "%PATH%;%INSTALL_DIR%\bin" >nul
echo [OK] HyperC v26 installed to %INSTALL_DIR%
pause
