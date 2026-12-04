@echo off
rem Gera de novo o "Instalador Mods HN2.exe" com os mods que estao no jogo agora.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Gerar_Instalador.ps1" %*
pause
