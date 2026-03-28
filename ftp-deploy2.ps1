# FTP deployment
$SERVER_IP = "8.135.66.50"
$SERVER_USER = "root"
$SERVER_PASSWORD = "Ab123465"
$CLIENT_DIR = "C:\Users\arui\Desktop\Trea\client\dist"

Write-Host "Uploading files via FTP..." -ForegroundColor Yellow
$ftpCmd = @"
open $SERVER_IP
$SERVER_USER
$SERVER_PASSWORD
lcd `"$CLIENT_DIR`"
cd /var/www/eduverse/
mput *
quit
"@

$ftpCmd | ftp -s:- $SERVER_IP

Write-Host "Client upload complete!" -ForegroundColor Green
