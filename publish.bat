@echo off
setlocal
rem ------------------------------------------------------------------
rem  publish.bat - saves all changes in this folder and pushes them
rem  to GitHub. node_modules is skipped (see .gitignore); pull.bat
rem  reinstalls it with "npm install".
rem ------------------------------------------------------------------

rem Always work in the folder this .bat file lives in
cd /d "%~dp0"

where git >nul 2>&1
if errorlevel 1 (
    echo Git is not installed or not on PATH. Get it from https://git-scm.com
    goto :fail
)

rem --- First run: turn this folder into a git repository --------------
if exist ".git" goto :check_remote
echo No git repository here yet - creating one.
git init -b main
if errorlevel 1 goto :fail

:check_remote
rem --- First run: connect to the GitHub repository ---------------------
git remote get-url origin >nul 2>&1
if not errorlevel 1 goto :commit
echo.
echo This folder is not linked to GitHub yet.
echo 1. Make a new repository on github.com (leave it EMPTY: no README).
echo 2. Copy its URL, e.g. https://github.com/yourname/text-editor.git
echo.
set "REPO_URL="
set /p "REPO_URL=Paste the GitHub repo URL: "
if "%REPO_URL%"=="" (
    echo No URL entered.
    goto :fail
)
git remote add origin "%REPO_URL%"
if errorlevel 1 goto :fail

:commit
rem --- Stage and commit everything that changed ------------------------
for /f "delims=" %%b in ('git branch --show-current') do set "BRANCH=%%b"
if "%BRANCH%"=="" (
    echo Could not tell which branch you are on.
    goto :fail
)

git add -A
git diff --cached --quiet
if not errorlevel 1 (
    echo No new changes to commit.
    goto :sync
)

echo.
set "MSG="
set /p "MSG=Describe your changes (or just press Enter): "
if "%MSG%"=="" set "MSG=Update %date% %time:~0,5%"
git commit -m "%MSG%"
if errorlevel 1 goto :fail

:sync
rem --- If GitHub already has this branch, merge its changes in first ---
git ls-remote --exit-code --heads origin "%BRANCH%" >nul 2>&1
if errorlevel 1 goto :push
echo.
echo Getting the latest changes from GitHub first...
git pull --no-rebase --no-edit --allow-unrelated-histories origin "%BRANCH%"
if errorlevel 1 (
    echo.
    echo Your changes and the ones on GitHub clash ^(merge conflict^).
    echo Fix the files git lists above, then run publish.bat again.
    goto :fail
)

:push
echo.
echo Pushing to GitHub...
git push -u origin "%BRANCH%"
if errorlevel 1 goto :fail

echo.
echo Done! Everything is on GitHub.
pause
exit /b 0

:fail
echo.
echo Publish did NOT finish - read the message above.
pause
exit /b 1
