@echo off
setlocal

set "ROOT=%~dp0"
set "PHP=C:\xampp\php\php.exe"

echo ============================================
echo   Menyalakan Website Kasir Cobek Mertua
echo ============================================

echo.
echo [1/3] Menyalakan MySQL (XAMPP)...
start "MySQL" /min "C:\xampp\mysql_start.bat"
timeout /t 6 /nobreak >nul

echo [2/3] Menyalakan backend Laravel di http://localhost:8000 ...
start "Backend Laravel" cmd /k "cd /d "%ROOT%backend" && "%PHP%" artisan serve --host=0.0.0.0 --port=8000"
timeout /t 3 /nobreak >nul

echo [3/3] Menyalakan server website di http://localhost:8081 ...
start "Web Server" cmd /k "cd /d "%ROOT%kasir_app\build\web" && "%PHP%" -S 0.0.0.0:8081"
timeout /t 3 /nobreak >nul

echo.
echo ============================================
echo   Selesai! Buka browser ke:
echo   http://localhost:8081
echo ============================================
echo.
echo (Jendela "Backend Laravel" dan "Web Server" biarkan tetap
echo  terbuka selama memakai website. Tutup jendela ini jika mau.)
echo.
pause
