@echo off
setlocal

REM ============================================================
REM Gera um unico .exe (dist\ApiControleEstoque.exe) que sobe a
REM API e o app Flutter juntos e abre sozinho no navegador.
REM Rode este script sempre que mudar algo no front ou no back.
REM Pre-requisitos nesta maquina: Flutter SDK e .NET 8 SDK.
REM ============================================================

echo ============================================
echo  1/3 - Gerando build web do Flutter...
echo ============================================
cd /d "%~dp0frontend\ControleEstoque\flutter_application_1"
call flutter build web --release
if errorlevel 1 (
    echo Falha ao gerar o build web do Flutter.
    pause
    exit /b 1
)

echo ============================================
echo  2/3 - Copiando build web para a API...
echo ============================================
set "WWWROOT=%~dp0backend\ApiControleDeEstoque\ApiControleEstoque\wwwroot"
if exist "%WWWROOT%" rmdir /s /q "%WWWROOT%"
mkdir "%WWWROOT%"
xcopy /e /i /y "build\web\*" "%WWWROOT%" >nul
if errorlevel 1 (
    echo Falha ao copiar o build web para a API.
    pause
    exit /b 1
)

echo ============================================
echo  3/3 - Publicando a API como .exe (self-contained)...
echo ============================================
cd /d "%~dp0backend\ApiControleDeEstoque\ApiControleEstoque"
dotnet publish -c Release -r win-x64 --self-contained true ^
    -p:PublishSingleFile=true ^
    -p:IncludeNativeLibrariesForSelfExtract=true ^
    -o "%~dp0dist"
if errorlevel 1 (
    echo Falha ao publicar a API.
    pause
    exit /b 1
)

echo ============================================
echo  Pronto! Para rodar o sistema, de dois cliques em:
echo  %~dp0dist\ApiControleEstoque.exe
echo  (abre sozinho em http://localhost:5010)
echo ============================================
pause
