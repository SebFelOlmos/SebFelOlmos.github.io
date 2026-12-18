@echo off
rem Live preview while editing: the page reloads every time you save a file.
rem Usage:  preview.bat es     (or en, pt; default is es)
cd /d "%~dp0"
set SITELANG=%1
if "%SITELANG%"=="" set SITELANG=es
powershell -NoProfile -ExecutionPolicy Bypass -File tools\sync.ps1
if errorlevel 1 exit /b 1
cd %SITELANG%
quarto preview
