@echo off
echo ========================================
echo   DESPLIEGUE DE BACKEND - POS VERDULERIA
echo ========================================
echo.

REM Verificar si Supabase CLI está instalado
where supabase >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Supabase CLI no está instalado
    echo.
    echo Instalando Supabase CLI con npm...
    npm install -g supabase
    if %ERRORLEVEL% NEQ 0 (
        echo [ERROR] No se pudo instalar Supabase CLI
        echo Por favor instala manualmente: npm install -g supabase
        pause
        exit /b 1
    )
)

echo [OK] Supabase CLI instalado
echo.

REM Verificar login
echo Verificando autenticacion...
supabase projects list >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [INFO] Necesitas hacer login en Supabase
    echo.
    supabase login
    if %ERRORLEVEL% NEQ 0 (
        echo [ERROR] Login fallido
        pause
        exit /b 1
    )
)

echo [OK] Autenticado en Supabase
echo.

REM Solicitar project-ref si no está linkeado
echo Verificando link al proyecto...
supabase status >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [INFO] Proyecto no linkeado
    echo.
    set /p PROJECT_REF="Ingresa tu Project Reference ID: "
    echo.
    echo Linkeando proyecto...
    supabase link --project-ref %PROJECT_REF%
    if %ERRORLEVEL% NEQ 0 (
        echo [ERROR] No se pudo linkear el proyecto
        echo Verifica que el Reference ID sea correcto
        pause
        exit /b 1
    )
)

echo [OK] Proyecto linkeado
echo.

REM Desplegar Edge Functions
echo ========================================
echo   DESPLEGANDO EDGE FUNCTIONS
echo ========================================
echo.

echo [1/3] Desplegando registrar-venta...
supabase functions deploy registrar-venta
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Fallo al desplegar registrar-venta
    pause
    exit /b 1
)
echo [OK] registrar-venta desplegada
echo.

echo [2/3] Desplegando obtener-dashboard-caja...
supabase functions deploy obtener-dashboard-caja
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Fallo al desplegar obtener-dashboard-caja
    pause
    exit /b 1
)
echo [OK] obtener-dashboard-caja desplegada
echo.

echo [3/3] Desplegando registrar-movimiento-caja...
supabase functions deploy registrar-movimiento-caja
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Fallo al desplegar registrar-movimiento-caja
    pause
    exit /b 1
)
echo [OK] registrar-movimiento-caja desplegada
echo.

REM Listar funciones desplegadas
echo ========================================
echo   FUNCIONES DESPLEGADAS
echo ========================================
echo.
supabase functions list

echo.
echo ========================================
echo   DESPLIEGUE COMPLETADO
echo ========================================
echo.
echo Tus Edge Functions estan ahora en produccion!
echo.
echo URLs de tus funciones:
echo - registrar-venta
echo - obtener-dashboard-caja
echo - registrar-movimiento-caja
echo.
echo Para ver logs: supabase functions logs [nombre-funcion]
echo.
pause
