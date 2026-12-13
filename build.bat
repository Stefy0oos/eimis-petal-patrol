@echo off
rem Assembles and links GALAXIAN.ASM inside DOSBox with MASM and LINK (as in episode 02).
rem MASM and LINK messages are saved in BUILD.LOG and printed at the end.
setlocal
cd /d "%~dp0"

rem Look for DOSBox (set DOSBOX_EXE yourself if it is somewhere else)
set "DOSBOX=%DOSBOX_EXE%"
if not defined DOSBOX if exist "C:\Program Files (x86)\DOSBox-0.74-3\DOSBox.exe" set "DOSBOX=C:\Program Files (x86)\DOSBox-0.74-3\DOSBox.exe"
if not defined DOSBOX if exist "C:\Program Files (x86)\DOSBox-0.74\DOSBox.exe" set "DOSBOX=C:\Program Files (x86)\DOSBox-0.74\DOSBox.exe"
if not defined DOSBOX if exist "C:\Program Files\DOSBox-0.74-3\DOSBox.exe" set "DOSBOX=C:\Program Files\DOSBox-0.74-3\DOSBox.exe"
if not defined DOSBOX (echo DOSBox not found. Set DOSBOX_EXE to the full path of DOSBox.exe & exit /b 1)
if not exist MASM.EXE (echo MASM.EXE is missing in this folder & exit /b 1)
if not exist LINK.EXE (echo LINK.EXE is missing in this folder & exit /b 1)

rem Remove old results so a failed build never leaves an old GALAXIAN.EXE behind
if exist BUILD.LOG del BUILD.LOG
if exist GALAXIAN.OBJ del GALAXIAN.OBJ
if exist GALAXIAN.EXE del GALAXIAN.EXE

"%DOSBOX%" -noconsole -c "mount c ." -c "c:" -c "masm /a galaxian.asm; > build.log" -c "link galaxian; >> build.log" -c "exit"

type BUILD.LOG
if not exist GALAXIAN.EXE (echo. & echo BUILD FAILED & exit /b 1)
echo. & echo BUILD OK
exit /b 0
