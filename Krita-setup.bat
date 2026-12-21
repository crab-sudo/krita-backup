```bat
@echo off
chcp 65001 >nul
setlocal

set "ZIP_FILE=%USERPROFILE%\Desktop\Krita_Backup.zip"
set "RESTORE_DIR=%TEMP%\Krita_Restore_%RANDOM%"

echo ========================================
echo          KRITA CONFIG SETUP
echo ========================================
echo.

if not exist "%ZIP_FILE%" (
    echo [ERROR] Backup archive not found!
    echo Expected: %ZIP_FILE%
    pause
    exit /b 1
)

tasklist /FI "IMAGENAME eq krita.exe" | find /I "krita.exe" >nul

if not errorlevel 1 (
    echo [ERROR] Close Krita before restoring configuration!
    pause
    exit /b 1
)

echo Extracting backup...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "Expand-Archive -LiteralPath '%ZIP_FILE%' -DestinationPath '%RESTORE_DIR%' -Force"

if errorlevel 1 (
    echo [ERROR] Failed to extract archive!
    pause
    exit /b 1
)

echo.
echo Restoring configuration files...

for %%F in (
    kritarc
    kritashortcutsrc
    kritadisplayrc
) do (
    if exist "%RESTORE_DIR%\%%F" (
        copy /Y "%RESTORE_DIR%\%%F" "%LOCALAPPDATA%\" >nul
        echo [OK] %%F
    ) else (
        echo [SKIP] %%F not found in backup
    )
)

echo.
echo Restoring user resources...

if exist "%RESTORE_DIR%\krita" (
    if not exist "%APPDATA%\krita" (
        mkdir "%APPDATA%\krita"
    )

    robocopy "%RESTORE_DIR%\krita" "%APPDATA%\krita" /E /R:2 /W:1 >nul

    if errorlevel 8 (
        echo [ERROR] Failed to restore resources!
        pause
        exit /b 1
    )

    echo [OK] Krita resources
) else (
    echo [SKIP] Resources directory not found in backup
)

rmdir /S /Q "%RESTORE_DIR%"

echo.
echo ========================================
echo Restore completed successfully!
echo Restart Krita to apply changes.
echo ========================================

pause
```