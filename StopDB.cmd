@echo off
cd /d "%~dp0backend"
setlocal
for /f "tokens=3" %%a in ('findstr /b "database.default.password" .env') do set "MYSQL_PWD=%%a"
C:\xampp\mysql\bin\mysqladmin.exe --no-defaults -h127.0.0.1 -P3317 -uroot shutdown
endlocal