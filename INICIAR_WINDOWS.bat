@echo off
cd /d "%~dp0"
if not exist "lib\ojdbc11.jar" (
 echo ERRO: Baixe ojdbc11.jar e coloque na pasta lib.
 pause
 exit /b 1
)
if "%ORACLE_PASSWORD%"=="" (
 echo Configure ORACLE_PASSWORD antes de executar. Veja README.md
 pause
 exit /b 1
)
if not exist build mkdir build
javac -encoding UTF-8 -cp "lib\ojdbc11.jar" -d build src\HidroSmartServer.java
if errorlevel 1 (pause & exit /b 1)
java -cp "build;lib\ojdbc11.jar" HidroSmartServer
pause
