@echo off
rem Shows the built site (docs\) exactly as GitHub Pages will serve it.
rem Open http://localhost:8000 in your browser. Close this window (or Ctrl+C) to stop.
cd /d "%~dp0"
if not exist docs\index.html (
  echo No hay sitio construido. Ejecuta build.bat primero.
  exit /b 1
)
echo Sitio en http://localhost:8000   (Ctrl+C para detener)
start "" http://localhost:8000
python -m http.server 8000 --bind 127.0.0.1 --directory docs
