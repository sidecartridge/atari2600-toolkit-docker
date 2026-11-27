@echo off
setlocal

REM Windows vcs2600 installer for atari2600-toolkit-docker

where docker >nul 2>&1
if %errorlevel% neq 0 (
    echo Docker not installed. Please install Docker Desktop first and then run this script again.
    exit /b 1
)
echo Docker is installed...

if "%DOCKER_ACCOUNT%"=="" set "DOCKER_ACCOUNT=logronoide"

set "VCS2600_IMAGE_TAG=%~1"
if "%~1"=="" (
    echo No version supplied. Using latest version.
    set "VCS2600_IMAGE_TAG=latest"
)

set "ARCH=%PROCESSOR_ARCHITECTURE%"
if defined PROCESSOR_ARCHITEW6432 set "ARCH=%PROCESSOR_ARCHITEW6432%"
if /I "%ARCH%"=="x86" set "ARCH=x86_64"
if /I "%ARCH%"=="AMD64" set "ARCH=x86_64"
if /I "%ARCH%"=="ARM64" set "ARCH=arm64"

set "THEDOCKER=%DOCKER_ACCOUNT%/atari2600-toolkit-docker-%ARCH%:%VCS2600_IMAGE_TAG%"
echo Pulling image %THEDOCKER%...
docker pull %THEDOCKER%
if errorlevel 1 (
    docker image inspect %THEDOCKER% >nul 2>&1
    if errorlevel 1 (
        echo ERROR: could not pull %THEDOCKER% and no local image with that tag exists.
        echo Check the version tag, the DOCKER_ACCOUNT value and your network connection. vcs2600 was NOT installed.
        exit /b 1
    )
    echo WARNING: could not pull %THEDOCKER%; using the local image with that tag.
)

set "INSTALL_DIR=%USERPROFILE%\AppData\Local\atari2600-toolkit-docker"
echo Installing to %INSTALL_DIR%...
if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"

set "TARGET=%INSTALL_DIR%\vcs2600.cmd"
echo Installing the command vcs2600 in %TARGET%...

> "%TARGET%" (
    echo @echo off
    echo setlocal
    echo if "%%DOCKER_ACCOUNT%%"=="" set "DOCKER_ACCOUNT=%DOCKER_ACCOUNT%"
    echo if "%%VCS2600_IMAGE_TAG%%"=="" set "VCS2600_IMAGE_TAG=%VCS2600_IMAGE_TAG%"
    echo if "%%VCS2600_WORKING_FOLDER%%"=="" ^(
    echo     set "VCS2600_WORKING_FOLDER=%%cd%%"
    echo     if not "%%VCS2600_QUIET%%"=="1" echo VCS2600_WORKING_FOLDER is empty: using %%cd%% as absolute path to source code working folder.
    echo ^) else ^(
    echo     if not "%%VCS2600_QUIET%%"=="1" echo VCS2600_WORKING_FOLDER is set: using %%VCS2600_WORKING_FOLDER%% as absolute path to source code working folder.
    echo ^)
    echo set "THEDOCKER=%%DOCKER_ACCOUNT%%/atari2600-toolkit-docker-%ARCH%:%%VCS2600_IMAGE_TAG%%"
    echo set "TTY_FLAG=-it"
    echo if "%%VCS2600_NO_TTY%%"=="1" set "TTY_FLAG="
    echo docker run --platform linux/%ARCH% %%TTY_FLAG%% --rm -v "%%VCS2600_WORKING_FOLDER%%:/workspace" %%THEDOCKER%% %%*
)

REM Add INSTALL_DIR to user PATH using reg.exe
for /f "usebackq tokens=2,*" %%A in (`reg query "HKCU\Environment" /v Path 2^>nul`) do set "UserPath=%%B"
if "%UserPath%"=="" (
    set "NewPath=%INSTALL_DIR%"
) else (
    echo %UserPath% | findstr /I /C:"%INSTALL_DIR%" >nul
    if errorlevel 1 (
        set "NewPath=%UserPath%;%INSTALL_DIR%"
    ) else (
        set "NewPath=%UserPath%"
    )
)
reg add "HKCU\Environment" /v Path /d "%NewPath%" /f >nul
echo Installed vcs2600 and added %INSTALL_DIR% to your user PATH.
echo.
echo To uninstall, simply delete this folder and remove it from your PATH.
echo.
echo You may need to restart your command prompt or log out and back in for changes to take effect.

endlocal
