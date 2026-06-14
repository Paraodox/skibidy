:: ================================================================
::  OPTIMIZADOR POR MODO — WINDOWS
::  Ejecutar como Administrador
::  Modos: 1=Juegos  2=Trabajo  3=Normal
:: ================================================================
@echo off
title Optimizador por Modo
color 0A
setlocal

:: ── VERIFICAR PERMISOS DE ADMINISTRADOR ────────────────────────
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo  ERROR: Ejecuta este script como Administrador.
    pause
    exit /b
)

:: ── MENU PRINCIPAL ─────────────────────────────────────────────
:MENU
cls
echo.
echo  ============================================
echo        OPTIMIZADOR POR MODO DE USO
echo  ============================================
echo.
echo    [1]  Modo JUEGOS       (maximo rendimiento)
echo    [2]  Modo TRABAJO      (estable y eficiente)
echo    [3]  Modo NORMAL       (restaurar Windows)
echo    [4]  Limpiar PC        (borrar temporales)
echo    [0]  Salir
echo.
set /p opcion="  Elige una opcion: "

if "%opcion%"=="1" goto JUEGOS
if "%opcion%"=="2" goto TRABAJO
if "%opcion%"=="3" goto NORMAL
if "%opcion%"=="4" goto LIMPIAR
if "%opcion%"=="0" exit
goto MENU

:: ================================================================
::  MODO 1 — JUEGOS
:: ================================================================
:JUEGOS
cls
echo.
echo  [MODO JUEGOS] Aplicando configuracion...
echo.

echo  Plan de energia: Alto rendimiento
powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c

echo  Desactivando SysMain (Superfetch)...
net stop SysMain >nul 2>&1
sc config SysMain start= disabled >nul

echo  Desactivando Windows Search...
net stop WSearch >nul 2>&1
sc config WSearch start= disabled >nul

echo  Desactivando Windows Update (temporal)...
net stop wuauserv >nul 2>&1
sc config wuauserv start= disabled >nul

echo  Desactivando Xbox Game Bar / DVR...
reg add "HKCUSOFTWAREMicrosoftWindowsCurrentVersionGameDVR" /v AppCaptureEnabled /t REG_DWORD /d 0 /f >nul
reg add "HKCUSystemGameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f >nul

echo  Desactivando notificaciones...
reg add "HKCUSOFTWAREMicrosoftWindowsCurrentVersionPushNotifications" /v ToastEnabled /t REG_DWORD /d 0 /f >nul

echo  Reduciendo efectos visuales...
reg add "HKCUSoftwareMicrosoftWindowsCurrentVersionExplorerVisualEffects" /v VisualFXSetting /t REG_DWORD /d 2 /f >nul

echo  Activando modo juego de Windows...
reg add "HKCUSOFTWAREMicrosoftGameBar" /v AllowAutoGameMode /t REG_DWORD /d 1 /f >nul
reg add "HKCUSOFTWAREMicrosoftGameBar" /v AutoGameModeEnabled /t REG_DWORD /d 1 /f >nul

echo  Liberando RAM...
PowerShell -NoProfile -Command "[System.GC]::Collect()" >nul

echo.
echo  MODO JUEGOS activado. Reinicia si notas mejoras adicionales.
echo.
pause
goto MENU

:: ================================================================
::  MODO 2 — TRABAJO
:: ================================================================
:TRABAJO
cls
echo.
echo  [MODO TRABAJO] Aplicando configuracion...
echo.

echo  Plan de energia: Equilibrado
powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e

echo  Activando SysMain (mejora apertura de apps frecuentes)...
sc config SysMain start= auto >nul
net start SysMain >nul 2>&1

echo  Activando Windows Search...
sc config WSearch start= auto >nul
net start WSearch >nul 2>&1

echo  Reactivando Windows Update...
sc config wuauserv start= auto >nul
net start wuauserv >nul 2>&1

echo  Desactivando notificaciones no esenciales...
reg add "HKCUSOFTWAREMicrosoftWindowsCurrentVersionPushNotifications" /v ToastEnabled /t REG_DWORD /d 0 /f >nul

echo  Desactivando Game Bar (innecesario en trabajo)...
reg add "HKCUSOFTWAREMicrosoftWindowsCurrentVersionGameDVR" /v AppCaptureEnabled /t REG_DWORD /d 0 /f >nul

echo  Liberando RAM...
PowerShell -NoProfile -Command "[System.GC]::Collect()" >nul

echo.
echo  MODO TRABAJO activado.
echo.
pause
goto MENU

:: ================================================================
::  MODO 3 — NORMAL (restaurar todo)
:: ================================================================
:NORMAL
cls
echo.
echo  [MODO NORMAL] Restaurando configuracion por defecto...
echo.

echo  Plan de energia: Equilibrado (default)
powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e

echo  Restaurando SysMain...
sc config SysMain start= auto >nul
net start SysMain >nul 2>&1

echo  Restaurando Windows Search...
sc config WSearch start= auto >nul
net start WSearch >nul 2>&1

echo  Restaurando Windows Update...
sc config wuauserv start= auto >nul
net start wuauserv >nul 2>&1

echo  Restaurando Game Bar...
reg add "HKCUSOFTWAREMicrosoftWindowsCurrentVersionGameDVR" /v AppCaptureEnabled /t REG_DWORD /d 1 /f >nul
reg add "HKCUSystemGameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 1 /f >nul

echo  Restaurando notificaciones...
reg add "HKCUSOFTWAREMicrosoftWindowsCurrentVersionPushNotifications" /v ToastEnabled /t REG_DWORD /d 1 /f >nul

echo  Restaurando efectos visuales...
reg add "HKCUSoftwareMicrosoftWindowsCurrentVersionExplorerVisualEffects" /v VisualFXSetting /t REG_DWORD /d 0 /f >nul

echo.
echo  MODO NORMAL restaurado.
echo.
pause
goto MENU

:: ================================================================
::  OPCION 4 — LIMPIAR PC
:: ================================================================
:LIMPIAR
cls
echo.
echo  [LIMPIAR] Borrando archivos temporales...
echo.

del /q /f /s "%TEMP%*" 2>nul
for /d %%i in ("%TEMP%*") do rd /s /q "%%i" 2>nul
del /q /f /s "C:WindowsTemp*" 2>nul
del /q /f /s "C:WindowsPrefetch*" 2>nul
ipconfig /flushdns >nul
PowerShell -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue"
PowerShell -NoProfile -Command "[System.GC]::Collect()" >nul

echo  Limpieza completada.
echo.
pause
goto MENU