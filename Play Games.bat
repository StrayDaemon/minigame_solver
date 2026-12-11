@echo off
setlocal
title Prolog Puzzle Arcade
if not exist "%~dp0src\main.pl" goto missing_game
for %%P in (swipl.exe) do set "arcade_prolog=%%~$PATH:P"
if not defined arcade_prolog if exist "%ProgramFiles%\swipl\bin\swipl.exe" set "arcade_prolog=%ProgramFiles%\swipl\bin\swipl.exe"
if not defined arcade_prolog if exist "%ProgramFiles(x86)%\swipl\bin\swipl.exe" set "arcade_prolog=%ProgramFiles(x86)%\swipl\bin\swipl.exe"
if not defined arcade_prolog goto missing_runner
"%arcade_prolog%" -q -f none -s "%~dp0src\main.pl"
if not errorlevel 1 exit /b 0
echo The arcade stopped unexpectedly. See the message above.
goto failed

:missing_game
echo Extract the whole ZIP first. Keep Play Games.bat beside the src folder.
goto failed

:missing_runner
echo Install SWI-Prolog for Windows from https://www.swi-prolog.org/download/stable
echo If you choose a custom folder, select the installer option to add it to PATH.
echo Then double-click Play Games.bat again.

:failed
pause
exit /b 1
