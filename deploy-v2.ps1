# 部署脚本 v2 - 使用安全字符串密码
$ErrorActionPreference = "Continue"

Write-Host "========================================"
Write-Host "Deploying to 8.135.66.50"
Write-Host "========================================"
Write-Host ""

# 配置
$Host = "8.135.66.50"
$User = "root"
$Pass = ConvertTo-SecureString "Ab123465" -AsPlainText -Force
$Credential = New-Object System.Management.Automation.PSCredential ($User, $Pass)

# 上传客户端文件
Write-Host "[1/2] Uploading client files..."
Write-Host "       To: /var/www/eduverse/"
Write-Host ""

$ftpScript = @"
open $Host
$User
Ab123465
binary
cd /var/www/eduverse/
lcd "C:\Users\arui\Desktop\Trea\client\dist"
prompt
mput *
bye
"@

$scriptPath = Join-Path $env:TEMP "ftp_script.txt"
$ftpScript | Out-File -FilePath $scriptPath -Encoding ASCII

# 使用 FTP 上传
cmd /c "echo n | ftp -s:$scriptPath"

Write-Host ""
Write-Host "[2/2] Uploading server index.js..."
Write-Host "       To: /root/server/src/"

$ftpScript2 = @"
open $Host
$User
Ab123465
binary
cd /root/server/src/
put "C:\Users\arui\Desktop\Trea\server\src\index.js"
bye
"@

$scriptPath2 = Join-Path $env:TEMP "ftp_script2.txt"
$ftpScript2 | Out-File -FilePath $scriptPath2 -Encoding ASCII

cmd /c "echo n | ftp -s:$scriptPath2"

# 清理
Remove-Item $scriptPath -ErrorAction SilentlyContinue
Remove-Item $scriptPath2 -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "========================================"
Write-Host "Deployment files uploaded!"
Write-Host "========================================"
Write-Host ""
Write-Host "Please SSH to server and run:"
Write-Host "  cd /root/server && pm2 restart index.js"
