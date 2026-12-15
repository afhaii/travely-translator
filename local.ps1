$ErrorActionPreference="Stop"
Set-Location "$PSScriptRoot\backend"
$bin='C:\xampp\mysql\bin'
$data="$PWD\writable\local-db"
if (!(Test-Path "$data\mysql")) {
    if (Test-Path .env) { throw "Ada .env lain. Periksa konfigurasi dahulu." }
    $secret=[guid]::NewGuid().ToString('N')
    & "$bin\mysql_install_db.exe" "--datadir=$data" --port=3317 "--password=$secret"
    if ($LASTEXITCODE) { throw "Inisialisasi database gagal" }
    @"
CI_ENVIRONMENT = production
app.baseURL = 'http://127.0.0.1:8080/'
database.default.hostname = 127.0.0.1
database.default.port = 3317
database.default.database = travely_local
database.default.username = travely
database.default.password = $secret
database.default.DBDriver = MySQLi
"@ | Set-Content .env -Encoding ASCII
}
$secret=((Get-Content .env | Select-String '^database.default.password = ').Line -split ' = ')[1]
if (!(Get-Process mysqld -ErrorAction SilentlyContinue | Where-Object {$_.Id -eq (Get-Content "$data\travely.pid" -ErrorAction SilentlyContinue)})) {
    $db=Start-Process "$bin\mysqld.exe" -WorkingDirectory $data -ArgumentList "--no-defaults --skip-name-resolve --innodb-buffer-pool-size=32M --basedir=C:\xampp\mysql --datadir=. --thread-stack=1M --skip-grant-tables=0 --skip-host-cache --skip-slave-start --skip-log-bin --skip-innodb-buffer-pool-load-at-startup --pid-file=travely.pid --port=3317 --bind-address=127.0.0.1 --console --default-time-zone=+00:00" -RedirectStandardError "$data\console.log" -WindowStyle Hidden -PassThru
    Start-Sleep -Seconds 3
    if ($db.HasExited) {throw "Database gagal. Cek writable\local-db\travely.err"}
}
$env:MYSQL_PWD=$secret
try {
    "CREATE DATABASE IF NOT EXISTS travely_local CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci; GRANT ALL ON travely_local.* TO 'travely'@'127.0.0.1' IDENTIFIED BY '$secret'; GRANT ALL ON travely_local.* TO 'travely'@'localhost' IDENTIFIED BY '$secret';" | & "$bin\mysql.exe" --no-defaults "--host=127.0.0.1" -P3317 -uroot
    if ($LASTEXITCODE) {throw 'Koneksi database gagal'}
} finally {Remove-Item Env:MYSQL_PWD}
php spark migrate
if ($LASTEXITCODE) {throw 'Migrasi gagal'}
php spark db:seed Demo
if ($LASTEXITCODE) {throw 'Seed gagal'}
php -S 127.0.0.1:8080 -t public vendor/codeigniter4/framework/system/rewrite.php


