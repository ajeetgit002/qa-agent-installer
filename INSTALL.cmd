@echo off
setlocal
rem Options: --get-node (download Node.js without asking), and everything install.mjs accepts. With any option
rem nothing is asked and the window does not wait.
set "QA_ASK=1"
if not "%~1"=="" set "QA_ASK="
rem The installer people get keeps everything in setup\; the source checkout has install.mjs next to this file.
set "QA_SETUP=%~dp0setup\install.mjs"
set "QA_BIN=%~dp0setup"
if not exist "%QA_SETUP%" set "QA_SETUP=%~dp0install.mjs"
if not exist "%QA_BIN%\install.mjs" set "QA_BIN=%~dp0.claude\qa-agent\bin"
if not exist "%QA_SETUP%" goto notextracted
if not exist "%QA_BIN%\find-node.cmd" goto notextracted

call "%QA_BIN%\find-node.cmd"
if defined QA_NODE goto install
if defined QA_NODE_OLD echo This Node.js is too old (22.12 or newer is needed): "%QA_NODE_OLD%"
if not defined QA_NODE_OLD echo Node.js was not found on this computer.
if /i "%~1"=="--get-node" goto download
if not defined QA_ASK goto manual

:menu
echo.
echo   1  Download Node.js now (official nodejs.org copy for this agent only, no administrator rights)
echo   2  I have Node.js in another folder - let me type it
echo   3  Stop, I will install it myself
set "QA_PICK="
set /p "QA_PICK=Type 1, 2 or 3 and press Enter: "
if "%QA_PICK%"=="1" goto download
if "%QA_PICK%"=="2" goto typed
if "%QA_PICK%"=="3" goto manual
if not defined QA_PICK goto manual
goto menu

:typed
set "QA_NODE="
set /p "QA_NODE=Folder that contains node.exe: "
if not defined QA_NODE goto menu
set "QA_NODE=%QA_NODE:"=%"
call "%QA_BIN%\find-node.cmd"
if defined QA_NODE goto install
echo There is no Node.js 22.12 or newer in that folder.
goto menu

:download
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%QA_BIN%\get-node.ps1"
call "%QA_BIN%\find-node.cmd"
if defined QA_NODE goto install

:manual
echo.
echo Install Node.js LTS from https://nodejs.org/ and run INSTALL.cmd again.
echo If your company blocks it, ask IT for "Node.js LTS". Nothing was installed.
if defined QA_ASK pause
exit /b 1

:notextracted
echo Some files are missing next to INSTALL.cmd. Extract the whole ZIP first (right-click, Extract All),
echo then run INSTALL.cmd from the extracted folder.
if defined QA_ASK pause
exit /b 1

:install
echo Using Node.js: "%QA_NODE%"
set "QA_ALLOW="
set "QA_TOOLS="
if not defined QA_ASK goto setup
if not exist "%USERPROFILE%\.claude" goto setup
findstr /l /c:"mcp__qa" "%USERPROFILE%\.claude\settings.json" >nul 2>nul
if not errorlevel 1 goto setup
echo.
echo The QA Agent tests with its own tools: they open Chrome, click, type and take screenshots in
echo your test application. Claude Code asks you to allow each of them, again and again.
echo Every other tool and every command still asks, whatever you choose here.
set /p "QA_ALLOW=Allow the QA Agent tools once for all? Type Y and Enter for yes, only Enter for no: "
if /i "%QA_ALLOW%"=="Y" set "QA_TOOLS=--allow-tools"
if /i "%QA_ALLOW%"=="YES" set "QA_TOOLS=--allow-tools"

:setup
"%QA_NODE%" "%QA_SETUP%" %* %QA_TOOLS%
set "EC=%ERRORLEVEL%"
if not defined QA_ASK exit /b %EC%
echo.
if "%EC%"=="0" echo Installation finished. Close and reopen Claude Code, Codex or Antigravity.
if "%EC%"=="0" echo Then open the folder of your project there and write:  /qa test the whole app https://your-test-site.com
if not "%EC%"=="0" echo Installation did NOT finish (exit code %EC%). The message above shows why.
pause
exit /b %EC%
