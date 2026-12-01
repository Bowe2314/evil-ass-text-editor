```bat
@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Evil Ass Text Editor - Git Updater

rem --------------------------------------------------
rem Configuration
rem --------------------------------------------------

set "REPO_URL=https://github.com/Bowe2314/evil-ass-text-editor"
set "BRANCH="
set "MAX_RETRIES=3"

cd /d "%~dp0"
if errorlevel 1 goto :fail

rem --------------------------------------------------
rem Colors
rem --------------------------------------------------

for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"

set "RESET=%ESC%[0m"
set "CYAN=%ESC%[96m"
set "GREEN=%ESC%[92m"
set "YELLOW=%ESC%[93m"
set "RED=%ESC%[91m"
set "GRAY=%ESC%[90m"
set "WHITE=%ESC%[97m"

cls
echo.
echo %CYAN%  EVIL ASS TEXT EDITOR%RESET%
echo %GRAY%  GitHub Update Utility%RESET%
echo.
echo %GRAY%  Repository: %REPO_URL%%RESET%
echo.

rem --------------------------------------------------
rem Environment Check
rem --------------------------------------------------

echo %CYAN%[1/5] Checking environment%RESET%

where git >nul 2>&1
if errorlevel 1 (
    echo %RED%  ERROR: Git is not installed or not on PATH.%RESET%
    echo %YELLOW%  Install Git from https://git-scm.com%RESET%
    goto :fail
)

echo %GREEN%  Git installation found.%RESET%

where npm >nul 2>&1
if errorlevel 1 (
    echo %RED%  ERROR: npm was not found.%RESET%
    echo %YELLOW%  Install Node.js from https://nodejs.org%RESET%
    goto :fail
)

echo %GREEN%  npm installation found.%RESET%
echo.

rem --------------------------------------------------
rem Initialize Repository
rem --------------------------------------------------

echo %CYAN%[2/5] Configuring repository%RESET%

if exist ".git" goto :check_remote

echo %YELLOW%  This folder is not linked to GitHub yet.%RESET%
echo.

set "OTHER_FILES="

for /f "delims=" %%f in ('dir /b /a 2^>nul ^| findstr /v /i /x "pull.bat"') do (
    set "OTHER_FILES=1"
)

if defined OTHER_FILES (
    echo %YELLOW%  WARNING: This folder already contains files.%RESET%
    echo %GRAY%  Matching files may be replaced during checkout.%RESET%
    echo.

    set "OK="
    set /p "OK=  Continue? (Y/N): "

    if /i not "!OK!"=="Y" (
        echo %YELLOW%  Operation cancelled.%RESET%
        goto :fail
    )
)

echo.
echo %GRAY%  Initializing Git repository...%RESET%

git init -b main
if errorlevel 1 goto :fail

:check_remote

git remote get-url origin >nul 2>&1

if errorlevel 1 (
    git remote add origin "%REPO_URL%"
) else (
    git remote set-url origin "%REPO_URL%"
)

if errorlevel 1 goto :fail

echo %GREEN%  Repository configured.%RESET%
echo.

rem --------------------------------------------------
rem Detect Default Branch
rem --------------------------------------------------

echo %GRAY%  Detecting GitHub default branch...%RESET%

git fetch origin
if errorlevel 1 (
    echo %RED%  ERROR: Could not fetch from GitHub.%RESET%
    goto :fail
)

set "BRANCH="

git remote set-head origin -a >nul 2>&1

for /f "delims=" %%h in ('git symbolic-ref --short refs/remotes/origin/HEAD 2^>nul') do (
    set "BRANCH=%%h"
)

if defined BRANCH (
    set "BRANCH=!BRANCH:origin/=!"
) else (
    set "BRANCH=main"
)

echo %GREEN%  Branch detected: !BRANCH!%RESET%
echo.

rem --------------------------------------------------
rem Synchronize Repository
rem --------------------------------------------------

echo %CYAN%[3/5] Downloading latest changes%RESET%

git show-ref --verify --quiet "refs/heads/!BRANCH!"

if errorlevel 1 (
    echo %GRAY%  Creating local tracking branch...%RESET%

    git checkout -f -B "!BRANCH!" --track "origin/!BRANCH!"
    if errorlevel 1 goto :fail

    goto :install
)

for /f "delims=" %%b in ('git branch --show-current') do (
    set "CURRENT_BRANCH=%%b"
)

if not "!CURRENT_BRANCH!"=="!BRANCH!" (
    echo %GRAY%  Switching to default branch...%RESET%

    git checkout "!BRANCH!"
    if errorlevel 1 goto :fail
)

echo %GRAY%  Pulling latest GitHub changes...%RESET%

git pull --no-rebase --no-edit --autostash origin "!BRANCH!"

if errorlevel 1 (
    echo.
    echo %RED%  ERROR: Git synchronization failed.%RESET%
    echo %YELLOW%  Check for merge conflicts or local repository issues.%RESET%
    goto :fail
)

echo.
echo %GREEN%  Repository successfully synchronized.%RESET%
echo.

rem --------------------------------------------------
rem Install Dependencies
rem --------------------------------------------------

:install

echo %CYAN%[4/5] Updating dependencies%RESET%
echo.

if not exist "package.json" (
    echo %YELLOW%  No package.json found. Skipping npm install.%RESET%
    goto :success
)

echo %GRAY%  Installing npm packages...%RESET%
echo.

call npm install

if errorlevel 1 (
    echo.
    echo %RED%  ERROR: npm install failed.%RESET%
    goto :fail
)

echo.
echo %GREEN%  Dependencies successfully installed.%RESET%
echo.

rem --------------------------------------------------
rem Success
rem --------------------------------------------------

:success

echo %CYAN%[5/5] Update completed%RESET%
echo.
echo %GREEN%  ========================================%RESET%
echo %GREEN%       UPDATE COMPLETED SUCCESSFULLY%RESET%
echo %GREEN%  ========================================%RESET%
echo.
echo %WHITE%  Repository: %REPO_URL%%RESET%
echo %WHITE%  Branch: !BRANCH!%RESET%
echo.
echo %GREEN%  Your project is now up to date.%RESET%
echo %GRAY%  Local changes were preserved where possible.%RESET%
echo.
pause
exit /b 0

rem --------------------------------------------------
rem Failure
rem --------------------------------------------------

:fail

echo.
echo %RED%  ========================================%RESET%
echo %RED%               UPDATE FAILED%RESET%
echo %RED%  ========================================%RESET%
echo.
echo %YELLOW%  Review the error messages above.%RESET%
echo %GRAY%  No intentional local file deletion was performed.%RESET%
echo.
pause
exit /b 1
```