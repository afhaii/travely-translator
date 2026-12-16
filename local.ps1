$ErrorActionPreference='Stop'
Set-Location "$PSScriptRoot\backend"
if (!(Test-Path .env)) {throw 'Siapkan backend/.env sesuai MULAI.md.'}
if (!(Test-Path vendor/autoload.php)) {throw 'Jalankan composer install --no-dev di folder backend.'}
$tcp = New-Object System.Net.Sockets.TcpClient
try { $tcp.Connect('127.0.0.1',3306) } catch {throw 'Klik Start MySQL di XAMPP Control Panel.'} finally { $tcp.Dispose() }
php -S 127.0.0.1:8080 -t public vendor/codeigniter4/framework/system/rewrite.php
