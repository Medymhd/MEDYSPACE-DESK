@echo off
cd /d "%~dp0..\.."
if not exist "%~dp0out" mkdir "%~dp0out"
"C:\Program Files\nodejs\node.exe" "%~dp0daily.mjs" --limit 40 --daily-cap 160 >> "%~dp0out\daily.log" 2>&1
