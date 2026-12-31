@echo off
chcp 65001 >nul
title MEB Sertifika Otomatik Kurulum

:: Yönetici izni kontrolü
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Yonetici izni isteniyor...
    powershell -NoProfile -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

echo ========================================
echo       MEB SERTIFIKA OTOMATIK KURULUM
echo ========================================
echo.

:: Sertifika dosyasini bul
set "CERT=%USERPROFILE%\Downloads\MEB_SERTIFIKASI.cer"

if not exist "%CERT%" (
    echo Sertifika Downloads klasorunde bulunamadi!
    echo.
    echo Dosya adi: MEB_SERTIFIKASI.cer
    pause
    exit /b 1
)

:: Android Studio keytool bul
set "KEYTOOL=C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe"

if not exist "%KEYTOOL%" (
    echo Android Studio keytool bulunamadi.
    echo Alternatif Java kurulumlari araniyor...

    for /f "delims=" %%K in ('where keytool.exe 2^>nul') do (
        set "KEYTOOL=%%K"
        goto FOUND
    )

    echo Keytool bulunamadi!
    pause
    exit /b 1
)

:FOUND
echo Keytool bulundu:
echo "%KEYTOOL%"
echo.
echo Sertifika yukleniyor...
echo.

:: Sertifika deposunda mevcut mu kontrol et
"%KEYTOOL%" -list -cacerts -alias meb_cert -storepass changeit >nul 2>&1

if %errorlevel% equ 0 (
    echo MEB sertifikasi zaten yuklu.
    pause
    exit /b 0
)

:: Sertifikayi yukle
"%KEYTOOL%" -importcert -trustcacerts -cacerts -noprompt -alias meb_cert -file "%CERT%" -storepass changeit

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo       SERTIFIKA BASARIYLA YUKLENDI!
    echo ========================================
) else (
    echo.
    echo SERTIFIKA YUKLENEMEDI!
    echo Hata mesajlarini kontrol edin.
)

echo.
pause