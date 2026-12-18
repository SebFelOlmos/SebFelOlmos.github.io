@echo off
setlocal
cd /d "%~dp0"

echo ========================================
echo 1/4 Copiando archivos compartidos (shared\)...
echo ========================================
powershell -NoProfile -ExecutionPolicy Bypass -File tools\sync.ps1
if errorlevel 1 exit /b 1

echo.
echo ========================================
echo 2/4 Renderizando los tres idiomas...
echo ========================================
for %%L in (en es pt) do (
  echo.
  echo ---- %%L ----
  pushd %%L
  call quarto render
  if errorlevel 1 (
    popd
    echo.
    echo ERROR al renderizar %%L. La carpeta docs NO se toco.
    exit /b 1
  )
  popd
)

echo.
echo ========================================
echo 3/4 Armando la carpeta docs...
echo ========================================
if exist docs rmdir /s /q docs
mkdir docs
xcopy /E /I /Y /Q en\_site docs\en >nul
xcopy /E /I /Y /Q es\_site docs\es >nul
xcopy /E /I /Y /Q pt\_site docs\pt >nul
copy /Y index.html docs\ >nul
echo Listo.

echo.
echo ========================================
echo 4/4 Revisando el sitio...
echo ========================================
powershell -NoProfile -ExecutionPolicy Bypass -File tools\check.ps1
if errorlevel 1 (
  echo.
  echo Hay problemas: revisalos antes de hacer push.
  exit /b 1
)

echo.
echo ========================================
echo BUILD COMPLETADO
echo ========================================
echo Siguiente paso: ejecuta  serve.bat  y mira el sitio en http://localhost:8000
echo Si todo esta bien:
echo   git add .
echo   git commit -m "Update site"
echo   git push
