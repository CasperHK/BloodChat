@echo off
setlocal

cd /d "%~dp0"

where blood >nul 2>nul
if errorlevel 1 (
    echo Blood is not available on PATH.
    echo Install Blood and ensure "blood" is added to PATH.
    pause
    exit /b 1
)

if defined BLOOD_CC (
    if not exist "%BLOOD_CC%" (
        echo BLOOD_CC points to a missing compiler: %BLOOD_CC%
        pause
        exit /b 1
    )
) else (
    where clang.exe >nul 2>nul
    if errorlevel 1 (
        if exist "C:\Program Files\LLVM\bin\clang.exe" (
            set "BLOOD_CC=C:\Program Files\LLVM\bin\clang.exe"
        ) else if exist "C:\Program Files (x86)\LLVM\bin\clang.exe" (
            set "BLOOD_CC=C:\Program Files (x86)\LLVM\bin\clang.exe"
        ) else (
            echo BloodChat requires LLVM Clang 16 or newer.
            echo Install it from an elevated PowerShell:
            echo   winget install --exact LLVM.LLVM
            echo.
            echo BloodChat also requires Visual Studio Build Tools 2022
            echo with the C++ desktop workload and Windows SDK.
            echo Install it from an elevated PowerShell:
            echo   winget install --exact Microsoft.VisualStudio.2022.BuildTools --override "--quiet --wait --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
            pause
            exit /b 1
        )
    )
)

echo Checking BloodChat...
blood check
if errorlevel 1 (
    echo BloodChat could not pass the type and effect check.
    pause
    exit /b 1
)

if not defined BLOOD_CC (
    if exist "C:\Program Files\LLVM\bin\clang.exe" (
        set "BLOOD_CC=C:\Program Files\LLVM\bin\clang.exe"
    ) else if exist "C:\Program Files (x86)\LLVM\bin\clang.exe" (
        set "BLOOD_CC=C:\Program Files (x86)\LLVM\bin\clang.exe"
    )
)

echo Starting BloodChat at http://127.0.0.1:8080
blood run

if errorlevel 1 (
    echo BloodChat stopped unexpectedly.
    pause
    exit /b 1
)