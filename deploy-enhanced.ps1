# Enhanced deployment script
$SERVER_USER = "root"
$SERVER_IP = "8.135.66.50"
$SERVER_PASSWORD = "Ab123465"
$SERVER_PORT = "22"

Write-Host "Starting deployment to $SERVER_IP..." -ForegroundColor Cyan

# FTP batch file for client upload
$ftpBatch = "C:\Users\arui\Desktop\Trea\ftp-temp.txt"
$batchContent = @"
open $SERVER_IP
$SERVER_USER
$SERVER_PASSWORD
binary
cd /var/www/eduverse/
lcd "C:\Users\arui\Desktop\Trea\client\dist"
prompt
mput *
close
bye
"@

Set-Content -Path $ftpBatch -Value $batchContent -Encoding ASCII
Write-Host "Uploading client files via FTP..." -ForegroundColor Yellow
ftp -s:$ftpBatch 8.135.66.50

if ($LASTEXITCODE -ne 0) {
    Write-Host "FTP failed, trying sftp..." -ForegroundColor Yellow
    
    # Try sftp
    $sftpScript = "C:\Users\arui\Desktop\Trea\sftp-batch.txt"
    $sftpContent = @"
open -Protocol=sftp -hostkey=* 8.135.66.50
user root Ab123465
lcd "C:\Users\arui\Desktop\Trea\client\dist"
cd /var/www/eduverse/
mput *
close
bye
"@
    
    Set-Content -Path $sftpScript -Value $sftpContent -Encoding ASCII
    ftp -s:$sftpScript 8.135.66.50
}
Write-Host "File transfer completed!" -ForegroundColor Green

# Restart server
Write-Host "Restarting server..." -ForegroundColor Yellow

# Try plink for SSH command
$plinkPath = "C:\Program Files (x86)\PuTTY\plink.exe"
if (Test-Path $plinkPath) {
    & $plinkPath -P 22 -pw "Ab123465" root@8.135.66.50 "cd /root/server && pm2 restart index.js"
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Server restarted successfully!" -ForegroundColor Green
    } else {
        Write-Host "Failed to restart server" -ForegroundColor Red
    }
} else {
    Write-Host "plink not found, trying ssh command..." -ForegroundColor Yellow
    
    # Try native SSH
    $sshCmd = "ssh -o StrictHostKeyChecking=no -p 22 root@8.135.66.50 ""cd /root/server && pm2 restart index.js"""
    cmd /c $sshCmd
}

Write-Host "Deployment complete!" -ForegroundColor Green
