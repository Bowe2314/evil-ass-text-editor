
@echo off
setlocal EnableExtensions

rem ------------------------------------------------------------------
rem publish.bat - commits changes and safely publishes to GitHub
rem ------------------------------------------------------------------

set "REPO_URL=https://github.com/Bowe2314/evil-ass-text-editor"
set "MAX_RETRIES=3"

cd /d "%~dp0"

where git >nul 2>&1
if errorlevel 1 (
    echo Git is not installed or not on PATH.
    goto :fail
)

rem Configure HTTP connection tolerance
git config --global http.lowSpeedLimit 0
git config --global http.lowSpeedTime 999999

rem --- Initialize repository if necessary ----------------------------

if exist ".git" goto :check_remote

echo Creating Git repository...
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

echo.
echo Publishing to %REPO_URL%

rem --- Determine branch ----------------------------------------------

for /f "delims=" %%b in ('git branch --show-current') do set "BRANCH=%%b"

if "%BRANCH%"=="" (
    echo Could not determine current branch.
    goto :fail
)

rem --- Stage and commit ----------------------------------------------

git add -A
if errorlevel 1 goto :fail

git diff --cached --quiet
if not errorlevel 1 (
    echo No new changes to commit.
    goto :sync
)

echo.
set "MSG="
set /p "MSG=Describe your changes (or press Enter): "

if "%MSG%"=="" set "MSG=Update %date% %time:~0,5%"

git commit -m "%MSG%"
if errorlevel 1 goto :fail

rem --- Synchronize with GitHub ---------------------------------------

:sync

git ls-remote --exit-code --heads origin "%BRANCH%" >nul 2>&1
if errorlevel 1 goto :push

echo.
echo Getting latest changes from GitHub...

git pull --no-rebase --no-edit --allow-unrelated-histories origin "%BRANCH%"
if errorlevel 1 (
    echo.
    echo Pull failed. Check for merge conflicts.
    goto :fail
)

rem --- Push with retries ---------------------------------------------

:push

set "ATTEMPT=1"

:retry

echo.
echo Pushing to GitHub... Attempt %ATTEMPT% of %MAX_RETRIES%

git push -u origin "%BRANCH%"
if not errorlevel 1 goto :success

echo.
echo Push failed. Checking whether GitHub received the commit...

for /f "tokens=1" %%h in ('git ls-remote origin "refs/heads/%BRANCH%"') do set "REMOTE_HASH=%%h"

for /f "tokens=1" %%h in ('git rev-parse HEAD') do set "LOCAL_HASH=%%h"

if "%REMOTE_HASH%"=="%LOCAL_HASH%" goto :success

if %ATTEMPT% GEQ %MAX_RETRIES% goto :fail

set /a ATTEMPT+=1

echo Waiting before retrying...
timeout /t 5 /nobreak >nul

goto :retry

:success

echo.
echo ==========================================
echo SUCCESS! Everything is on GitHub.
echo ==========================================
pause
exit /b 0

:fail

echo.
echo ==========================================
echo PUBLISH FAILED.
echo Check the Git error messages above.
echo ==========================================
pause
exit /b 1
