
@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Evil Ass Text Editor - Git Publisher

rem --------------------------------------------------
rem Configuration
rem --------------------------------------------------

set "REPO_URL=https://github.com/Bowe2314/evil-ass-text-editor"
set "MAX_RETRIES=3"
set "BRANCH="

cd /d "%~dp0"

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
echo %GRAY%  GitHub Publishing Utility%RESET%
echo.
echo %GRAY%  Repository: %REPO_URL%%RESET%
echo.

rem --------------------------------------------------
rem Check Git
rem --------------------------------------------------

echo %CYAN%[1/6] Checking environment%RESET%

where git >nul 2>&1
if errorlevel 1 (
    echo %RED%  ERROR: Git is not installed or not on PATH.%RESET%
    goto :fail
)

echo %GREEN%  Git installation found.%RESET%

rem --------------------------------------------------
rem Initialize repository
rem --------------------------------------------------

if exist ".git" goto :remote

echo %YELLOW%  Initializing Git repository...%RESET%

git init -b main
if errorlevel 1 goto :fail

:remote

git remote get-url origin >nul 2>&1
if errorlevel 1 (
    git remote add origin "%REPO_URL%"
) else (
    git remote set-url origin "%REPO_URL%"
)

if errorlevel 1 goto :fail

for /f "delims=" %%b in ('git branch --show-current') do set "BRANCH=%%b"

if not defined BRANCH (
    echo %RED%  ERROR: Could not determine current branch.%RESET%
    goto :fail
)

echo %GREEN%  Repository configured.%RESET%
echo %GRAY%  Branch: !BRANCH!%RESET%
echo.

rem --------------------------------------------------
rem Configure Git
rem --------------------------------------------------

echo %CYAN%[2/6] Configuring Git%RESET%

git config --global http.lowSpeedLimit 0
git config --global http.lowSpeedTime 999999

echo %GREEN%  Git configuration ready.%RESET%
echo.

rem --------------------------------------------------
rem Configure exclusions
rem --------------------------------------------------

echo %CYAN%[3/6] Configuring excluded folders%RESET%

if not exist ".gitignore" type nul > ".gitignore"

findstr /x /c:"dist/" ".gitignore" >nul
if errorlevel 1 echo dist/>>".gitignore"

findstr /x /c:"out/" ".gitignore" >nul
if errorlevel 1 echo out/>>".gitignore"

findstr /x /c:"node_modules/" ".gitignore" >nul
if errorlevel 1 echo node_modules/>>".gitignore"

echo %GREEN%  Excluded: dist/%RESET%
echo %GREEN%  Excluded: out/%RESET%
echo %GREEN%  Excluded: node_modules/%RESET%
echo.

rem --------------------------------------------------
rem Stage changes
rem --------------------------------------------------

echo %CYAN%[4/6] Preparing changes%RESET%

git add -A
if errorlevel 1 goto :fail

git rm -r --cached --ignore-unmatch -- dist out node_modules
if errorlevel 1 goto :fail

git diff --cached --quiet
if not errorlevel 1 (
    echo %YELLOW%  No new changes to commit.%RESET%
    goto :sync
)

echo %WHITE%  Enter a description of your changes.%RESET%
set "MSG="
set /p "MSG=  Commit message: "

if not defined MSG set "MSG=Update %date% %time:~0,5%"

git commit -m "%MSG%"
if errorlevel 1 goto :fail

echo %GREEN%  Changes committed successfully.%RESET%
echo.

rem --------------------------------------------------
rem Synchronize
rem --------------------------------------------------

:sync

echo %CYAN%[5/6] Synchronizing with GitHub%RESET%

git ls-remote --exit-code --heads origin "!BRANCH!" >nul 2>&1
if errorlevel 1 goto :push

echo %GRAY%  Checking remote changes...%RESET%

git pull --no-rebase --no-edit --allow-unrelated-histories origin "!BRANCH!"
if errorlevel 1 (
    echo %RED%  ERROR: Synchronization failed.%RESET%
    echo %YELLOW%  Check for merge conflicts.%RESET%
    goto :fail
)

echo %GREEN%  Repository synchronized.%RESET%
echo.

rem --------------------------------------------------
rem Push with retries
rem --------------------------------------------------

:push

echo %CYAN%[6/6] Publishing to GitHub%RESET%

set "ATTEMPT=1"

:retry

echo.
echo %WHITE%  Upload attempt !ATTEMPT! of %MAX_RETRIES%%RESET%

git push -u origin "!BRANCH!"
if not errorlevel 1 goto :success

echo.
echo %YELLOW%  Upload failed. Checking remote status...%RESET%

set "REMOTE_HASH="
set "LOCAL_HASH="

for /f "tokens=1" %%h in ('git ls-remote origin "refs/heads/!BRANCH!"') do set "REMOTE_HASH=%%h"

for /f "tokens=1" %%h in ('git rev-parse HEAD') do set "LOCAL_HASH=%%h"

if defined REMOTE_HASH (
    if "!REMOTE_HASH!"=="!LOCAL_HASH!" goto :success
)

if !ATTEMPT! GEQ %MAX_RETRIES% goto :fail

set /a ATTEMPT+=1

echo %GRAY%  Retrying in 10 seconds...%RESET%
timeout /t 10 /nobreak >nul

goto :retry

rem --------------------------------------------------
rem Success
rem --------------------------------------------------

:success

echo.
echo %GREEN%  PUBLISH COMPLETED SUCCESSFULLY%RESET%
echo.
echo %WHITE%  Repository: %REPO_URL%%RESET%
echo %WHITE%  Branch: !BRANCH!%RESET%
echo.
echo %GREEN%  Excluded folders:%RESET%
echo %GRAY%    dist/%RESET%
echo %GRAY%    out/%RESET%
echo %GRAY%    node_modules/%RESET%
echo.
echo %GREEN%  Your local files remain untouched.%RESET%
echo.

pause
exit /b 0

rem --------------------------------------------------
rem Failure
rem --------------------------------------------------

:fail

echo.
echo %RED%  PUBLISH FAILED%RESET%
echo.
echo %YELLOW%  Review the Git errors above.%RESET%
echo %GRAY%  Your local files have not been deleted.%RESET%
echo.

pause
exit /b 1
