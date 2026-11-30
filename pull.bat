@echo off
setlocal
rem ------------------------------------------------------------------
rem  pull.bat - downloads the latest version from GitHub into this
rem  folder, then runs "npm install" so node_modules is up to date.
rem ------------------------------------------------------------------

rem The GitHub repository this project always pulls from
set "REPO_URL=https://github.com/Bowe2314/evil-ass-text-editor"

rem Always work in the folder this .bat file lives in
cd /d "%~dp0"

where git >nul 2>&1
if errorlevel 1 (
    echo Git is not installed or not on PATH. Get it from https://git-scm.com
    goto :fail
)

if exist ".git" goto :check_remote

rem --- Folder is not a repository yet: download the project into it ----
echo This folder is not linked to GitHub yet.

rem Warn if there is anything here besides pull.bat itself
set "OTHER_FILES="
for /f "delims=" %%f in ('dir /b /a 2^>nul ^| findstr /v /i /x "pull.bat"') do set "OTHER_FILES=1"
if not defined OTHER_FILES goto :download
echo.
echo WARNING: this folder already has files in it. Any file with the
echo same name as one on GitHub will be replaced by the GitHub version.
set "OK="
set /p "OK=Continue? (Y/N): "
if /i not "%OK%"=="Y" (
    echo Cancelled. Nothing was changed.
    goto :fail
)

:download
git init -b main
if errorlevel 1 goto :fail
git remote add origin "%REPO_URL%"
if errorlevel 1 goto :fail
echo Downloading the project from %REPO_URL%
git fetch origin
if errorlevel 1 goto :fail

rem Use whatever branch GitHub has as its default (usually main)
set "BRANCH=main"
git remote set-head origin -a >nul 2>&1
for /f "delims=" %%h in ('git symbolic-ref --short refs/remotes/origin/HEAD 2^>nul') do set "BRANCH=%%h"
set "BRANCH=%BRANCH:origin/=%"
git checkout -f -B "%BRANCH%" --track "origin/%BRANCH%"
if errorlevel 1 goto :fail
goto :install

:check_remote
rem Always point at the fixed GitHub repository
git remote get-url origin >nul 2>&1
if errorlevel 1 (
    git remote add origin "%REPO_URL%"
) else (
    git remote set-url origin "%REPO_URL%"
)
if errorlevel 1 goto :fail

for /f "delims=" %%b in ('git branch --show-current') do set "BRANCH=%%b"
if "%BRANCH%"=="" (
    echo Could not tell which branch you are on.
    goto :fail
)

rem --- Download and merge the latest changes ---------------------------
echo Getting the latest changes from %REPO_URL%
rem --autostash keeps any unsaved local edits safe during the pull
git pull --no-rebase --no-edit --autostash origin "%BRANCH%"
if errorlevel 1 (
    echo.
    echo The pull failed. If git mentions a conflict, fix the files it
    echo lists, then run pull.bat again.
    goto :fail
)
git branch --set-upstream-to="origin/%BRANCH%" >nul 2>&1

:install
rem --- Reinstall packages (node_modules is not stored on GitHub) -------
where npm >nul 2>&1
if errorlevel 1 (
    echo.
    echo npm was not found, so packages were not installed.
    echo Install Node.js from https://nodejs.org and run "npm install".
    goto :fail
)
echo.
echo Installing packages...
call npm install
if errorlevel 1 goto :fail

echo.
echo Done! You have the latest version.
pause
exit /b 0

:fail
echo.
echo Pull did NOT finish - read the message above.
pause
exit /b 1
