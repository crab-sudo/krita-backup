```bat
@echo off
chcp 65001 >nul
setlocal

set "BACKUP_DIR=%USERPROFILE%\Desktop\Krita_Backup"
set "ZIP_FILE=%USERPROFILE%\Desktop\Krita_Backup.zip"

echo ========================================
echo          KRITA CONFIG BACKUP
echo ========================================
echo.

if exist "%BACKUP_DIR%" (
    rmdir /S /Q "%BACKUP_DIR%"
)

mkdir "%BACKUP_DIR%"

echo Copying configuration files...

for %%F in (
    kritarc
    kritashortcutsrc
    kritadisplayrc
) do (
    if exist "%LOCALAPPDATA%\%%F" (
        copy /Y "%LOCALAPPDATA%\%%F" "%BACKUP_DIR%\" >nul
        echo [OK] %%F
    ) else (
        echo [SKIP] %%F not found
    )
)

echo.
echo Copying user resources...

if exist "%APPDATA%\krita" (
    robocopy "%APPDATA%\krita" "%BACKUP_DIR%\krita" /E /R:2 /W:1 >nul

    if errorlevel 8 (
        echo [ERROR] Failed to copy resources!
        pause
        exit /b 1
    )

    echo [OK] Krita resources
) else (
    echo [SKIP] Resources directory not found
)

echo.
echo Creating ZIP archive...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "Compress-Archive -Path '%BACKUP_DIR%\*' -DestinationPath '%ZIP_FILE%' -Force"

if errorlevel 1 (
    echo [ERROR] Failed to create archive!
    pause
    exit /b 1
)

rmdir /S /Q "%BACKUP_DIR%"

echo.
echo ========================================
echo Backup completed successfully!
echo Location: %ZIP_FILE%
echo ========================================

pause
```