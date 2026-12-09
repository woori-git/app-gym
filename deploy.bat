@echo off
title Deploy Absensi Gym
cd /d "%~dp0"

if not exist "firebase.json" (
  echo File firebase.json tidak ditemukan.
  echo Ekstrak dulu zip-nya, lalu jalankan deploy.bat dari folder hasil ekstrak.
  pause
  exit /b 1
)

where firebase >nul 2>nul
if errorlevel 1 (
  echo Firebase CLI belum terpasang. Memasang sekarang...
  call npm install -g firebase-tools
  if errorlevel 1 (
    echo.
    echo Gagal memasang. Pastikan Node.js sudah diinstall dari https://nodejs.org
    pause
    exit /b 1
  )
)

rem ===== Akun Google khusus proyek gym (disimpan di akun-gym.txt) =====
set AKUN=
if exist "akun-gym.txt" set /p AKUN=<"akun-gym.txt"

if "%AKUN%"=="" (
  echo.
  echo Akun Google yang sudah login di Firebase CLI:
  call firebase login:list
  echo.
  echo Ketik EMAIL akun Google pemilik proyek apps-gym-2e40a
  echo ^(BUKAN akun baksobakar92^).
  set /p AKUN=Email akun gym:
)
if "%AKUN%"=="" (
  echo Email belum diisi.
  pause
  exit /b 1
)

call firebase login:list 2>nul | findstr /i /c:"%AKUN%" >nul
if errorlevel 1 (
  echo.
  echo Akun %AKUN% belum login. Browser akan terbuka, login dengan akun itu.
  call firebase login:add %AKUN%
)

echo %AKUN%>"akun-gym.txt"

echo.
echo Memakai akun: %AKUN%
echo.
echo Pilih yang ingin di-update:
echo   1. Aplikasi saja (biasa dipakai)
echo   2. Aplikasi + Firestore rules
echo   3. Ganti akun gym
set PIL=
set /p PIL=Ketik 1, 2 atau 3 lalu Enter [1]:
if "%PIL%"=="" set PIL=1
if "%PIL%"=="3" (
  del "akun-gym.txt" >nul 2>nul
  echo Akun direset. Jalankan deploy.bat lagi.
  pause
  exit /b 0
)

echo.
if "%PIL%"=="2" (
  call firebase deploy --only hosting,firestore:rules --project apps-gym-2e40a --account %AKUN%
) else (
  call firebase deploy --only hosting --project apps-gym-2e40a --account %AKUN%
)

if errorlevel 1 (
  echo.
  echo Deploy GAGAL. Lihat pesan error di atas.
  echo Jika error "permission", kemungkinan email salah: jalankan lagi dan pilih 3.
) else (
  echo.
  echo Selesai! Buka https://apps-gym-2e40a.web.app
)
pause
