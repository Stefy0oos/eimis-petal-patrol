@echo off
rem Opens GALAXIAN.EXE in DOSBox. CPU cycles are raised because every pixel is drawn with INT 10h.
setlocal
cd /d "%~dp0"
set "DOSBOX=%DOSBOX_EXE%"
if not defined DOSBOX if exist "C:\Program Files (x86)\DOSBox-0.74-3\DOSBox.exe" set "DOSBOX=C:\Program Files (x86)\DOSBox-0.74-3\DOSBox.exe"
if not defined DOSBOX if exist "C:\Program Files (x86)\DOSBox-0.74\DOSBox.exe" set "DOSBOX=C:\Program Files (x86)\DOSBox-0.74\DOSBox.exe"
if not defined DOSBOX if exist "C:\Program Files\DOSBox-0.74-3\DOSBox.exe" set "DOSBOX=C:\Program Files\DOSBox-0.74-3\DOSBox.exe"
if not defined DOSBOX (echo DOSBox not found. Set DOSBOX_EXE to the full path of DOSBox.exe & exit /b 1)
if not exist GALAXIAN.EXE (echo GALAXIAN.EXE not found. Run build.bat first & exit /b 1)
start "" "%DOSBOX%" -noconsole -c "mount c ." -c "c:" -c "config -set cpu cycles=max" -c "galaxian"
