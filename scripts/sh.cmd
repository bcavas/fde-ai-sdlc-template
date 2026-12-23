@echo off
rem Runs one of this repository's Bash scripts on Windows, from PowerShell or cmd, with the Bash that Git installs.
rem Usage: scripts\sh.cmd scripts/verify.sh [arguments]
rem Plain "bash" is not safe on Windows: it can start WSL, a separate Linux machine without your tools.
rem The hooks in .github\hooks use this file too. macOS and Linux run the scripts directly.
setlocal
set "GIT_CORE="
for /f "delims=" %%i in ('git --exec-path 2^>nul') do set "GIT_CORE=%%i"
if not defined GIT_CORE goto :missing
set "GIT_BASH=%GIT_CORE%/../../../bin/bash.exe"
if not exist "%GIT_BASH%" goto :missing
rem The first argument may be typed with backslashes, as tab completion does.
set "SH_SCRIPT=%~1"
if not defined SH_SCRIPT goto :usage
set "SH_SCRIPT=%SH_SCRIPT:\=/%"
"%GIT_BASH%" -c "shift; exec bash \"$SH_SCRIPT\" \"$@\"" sh %*
exit /b %ERRORLEVEL%
:usage
echo Usage: scripts\sh.cmd scripts/verify.sh [arguments] 1>&2
exit /b 2
:missing
echo scripts\sh.cmd: cannot find Git Bash. Install Git for Windows: winget install Git.Git 1>&2
exit /b 2
