$host = "8.135.66.50"
$user = "root"
$pass = "Ab123465"

Write-Host "========================================"
Write-Host "开始部署到服务器 $host"
Write-Host "========================================"

# 上传客户端文件
Write-Host ""
Write-Host "[1/2] 上传客户端文件..."

$ftpScript = "C:\Users\arui\Desktop\Trea\ftp_client.txt"
$script = "open $host`n$user`n$pass`nbinary`ncd /var/www/eduverse/`nlcd `"C:\Users\arui\Desktop\Trea\client\dist`"`nmput *`nbye`n"
$script | Out-File -FilePath $ftpScript -Encoding ASCII

ftp -s:$ftpScript

# 上传服务器文件
Write-Host ""
Write-Host "[2/2] 上传服务器端 index.js..."

$serverScript = "C:\Users\arui\Desktop\Trea\ftp_server.txt"
$serverScriptContent = "open $host`n$user`n$pass`nbinary`ncd /root/server/src/`nput `"C:\Users\arui\Desktop\Trea\server\src\index.js`"`nbye`n"
$serverScriptContent | Out-File -FilePath $serverScript -Encoding ASCII

ftp -s:$serverScript

# 清理
Remove-Item $ftpScript -ErrorAction SilentlyContinue
Remove-Item $serverScript -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "========================================"
Write-Host "文件上传完成!"
Write-Host "========================================"
Write-Host ""
Write-Host "请在服务器上执行以下命令重启服务:"
Write-Host 'cd /root/server && pm2 restart index.js'
