@echo off
title Upload RITMEBELAJAR ke GitHub
echo ========================================================
echo   Sedang mengunggah seluruh codingan Flutter ke GitHub...
echo ========================================================
echo.

cd /d C:\fluter
git remote set-url origin https://github.com/eminartibetaria-design/RitmeBelajar.git
git add .
git commit -m "feat: upload lengkap ritmebelajar siap build apk"
git push -u origin main --force

echo.
echo ========================================================
echo   SELESAI!
echo   Buka tab Actions di GitHub kamu, APK sedang dibuat!
echo ========================================================
pause
