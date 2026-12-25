@echo off
rem Sets QA_NODE to a Node.js 22.12+ node.exe, or leaves it empty. QA_NODE_OLD = an older one that was seen.
rem Used by INSTALL.cmd and qa.cmd (call it; no setlocal here on purpose). Order: your own QA_NODE, the one the
rem installer saved, PATH, the registry, the usual folders and version managers, the copy the installer downloaded.
set "QA_TRY=%QA_NODE%"
set "QA_NODE="
set "QA_NODE_OLD="
set "QA_SYS=%SystemRoot%\System32"
if defined QA_TRY call :try "%QA_TRY%"
if defined QA_TRY call :try "%QA_TRY%\node.exe"
if exist "%~dp0..\node-path.txt" for /f "usebackq delims=" %%p in ("%~dp0..\node-path.txt") do call :try "%%p"
for /f "delims=" %%p in ('%QA_SYS%\where.exe node.exe 2^>nul') do call :try "%%p"
rem QA_NODE_PATH_ONLY=1 stops here and at the home folder (used by the tests).
if defined QA_NODE_PATH_ONLY goto home
for %%k in (HKLM HKCU) do for %%w in (64 32) do for /f "tokens=2,*" %%a in ('%QA_SYS%\reg.exe query %%k\SOFTWARE\Node.js /v InstallPath /reg:%%w 2^>nul ^| %QA_SYS%\findstr.exe REG_') do call :try "%%b\node.exe"
rem PATH as saved in Windows: this window may be older than the Node.js installation.
for /f "tokens=2,*" %%a in ('%QA_SYS%\reg.exe query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v Path 2^>nul ^| %QA_SYS%\findstr.exe REG_') do call :dirs "%%b"
for /f "tokens=2,*" %%a in ('%QA_SYS%\reg.exe query HKCU\Environment /v Path 2^>nul ^| %QA_SYS%\findstr.exe REG_') do call :dirs "%%b"
call :try "%ProgramW6432%\nodejs\node.exe"
call :try "%ProgramFiles%\nodejs\node.exe"
call :try "%ProgramFiles(x86)%\nodejs\node.exe"
call :try "%ProgramData%\chocolatey\bin\node.exe"
for %%d in (C D E F G) do call :try "%%d:\nodejs\node.exe"
for %%d in (C D E F G) do call :try "%%d:\Program Files\nodejs\node.exe"
if defined NVM_SYMLINK call :try "%NVM_SYMLINK%\node.exe"
if defined NVM_HOME call :versions "%NVM_HOME%" "" v*
if defined VOLTA_HOME call :versions "%VOLTA_HOME%\tools\image\node" "" *
if defined FNM_DIR call :versions "%FNM_DIR%\node-versions" "\installation" v*
call :versions "%ProgramData%\scoop\apps" "\current" nodejs*
call :versions "%ProgramData%\nvm" "" v*
:home
call :try "%LOCALAPPDATA%\Programs\nodejs\node.exe"
call :try "%LOCALAPPDATA%\nodejs\node.exe"
call :versions "%APPDATA%\nvm" "" v*
call :versions "%LOCALAPPDATA%\nvm" "" v*
call :versions "%LOCALAPPDATA%\Volta\tools\image\node" "" *
call :versions "%APPDATA%\fnm\node-versions" "\installation" v*
call :versions "%LOCALAPPDATA%\fnm\node-versions" "\installation" v*
call :versions "%LOCALAPPDATA%\mise\installs\node" "" *
call :versions "%USERPROFILE%\scoop\apps" "\current" nodejs*
call :versions "%USERPROFILE%\.claude\qa-node" "" node-v*
set "QA_TRY="
exit /b 0

:try
if defined QA_NODE exit /b 0
if not exist "%~1" exit /b 0
if exist "%~1\" exit /b 0
"%~1" -e "var v=process.versions.node.split('.');process.exit(v[0]>22||(v[0]==22&&v[1]>=12)?0:9)" >nul 2>nul
if errorlevel 1 goto tooold
set "QA_NODE=%~f1"
exit /b 0
:tooold
if not defined QA_NODE_OLD set "QA_NODE_OLD=%~f1"
exit /b 0

rem :versions <folder> <sub-folder> <pattern>   one folder per version, newest name first
:versions
if defined QA_NODE exit /b 0
if not exist "%~1\" exit /b 0
for /f "delims=" %%v in ('dir /b /ad /o-n "%~1\%~3" 2^>nul') do call :try "%~1\%%v%~2\node.exe"
exit /b 0

:dirs
if defined QA_NODE exit /b 0
call set "QA_TRY=%~1"
for %%d in ("%QA_TRY:;=" "%") do call :try "%%~d\node.exe"
exit /b 0
