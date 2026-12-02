@echo off
setlocal
chcp 65001 >nul
pushd "%~dp0" || exit /b 1
 
if not exist "dbt_project.yml" (
    echo ERREUR : placez ce fichier a la racine du projet dbt IPRET.
    goto :error
)
 
if exist ".venv\Scripts\activate.bat" (
    call ".venv\Scripts\activate.bat"
    if errorlevel 1 goto :error
) else if exist "..\.venv\Scripts\activate.bat" (
    call "..\.venv\Scripts\activate.bat"
    if errorlevel 1 goto :error
)
 
where dbt >nul 2>&1
if errorlevel 1 (
    echo ERREUR : dbt introuvable. Activez votre environnement virtuel.
    goto :error
)
 
echo [1/3] Verification de la connexion Snowflake
call dbt debug
if errorlevel 1 goto :error
 
echo [2/3] Construction du projet IPRET (sans tests)
call dbt build --exclude test_type:data path:models/example
if errorlevel 1 goto :error
 
echo [3/3] Generation de la documentation
call dbt docs generate
if errorlevel 1 goto :error
 
echo.
echo SUCCES : pipeline dbt IPRET termine.
popd
exit /b 0
 
:error
echo ECHEC : consultez les messages ci-dessus et logs\dbt.log.
popd
exit /b 1