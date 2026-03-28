# PowerShell deployment script with password handling
$SERVER_USER = "root"
$SERVER_IP = "8.135.66.50"
$SERVER_PORT = "22"
$SERVER_PASSWORD = "Ab123465"
$SERVER_JS_PATH = "/root/server/src/"
$SERVER_CLIENT_PATH = "/var/www/eduverse/"

Write-Host "Starting deployment to $SERVER_IP..." -ForegroundColor Cyan

# Check if OpenSSH scp is available
$scpPath = Get-Command scp -ErrorAction SilentlyContinue
if ($scpPath) {
    Write-Host "Using OpenSSH scp..." -ForegroundColor Yellow
    
    # Create a batch file for scp with SSH password via stdin
    $batchContent = @"
open $SERVER_IP $SERVER_PORT
user $SERVER_USER $SERVER_PASSWORD
lcd "C:\Users\arui\Desktop\Trea\client\dist"
cd $SERVER_CLIENT_PATH
prompt
mput *
close
quit
"@
    
    $batchFile = "C:\Users\arui\Desktop\Trea\ftp-temp-batch.txt"
    Set-Content -Path $batchFile -Value $batchContent -Encoding ASCII
    
    # Try FTP first
    Write-Host "Trying FTP upload..." -ForegroundColor Yellow
    $ftpResult = ftp -s:$batchFile 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Client uploaded via FTP!" -ForegroundColor Green
    } else {
        Write-Host "FTP failed, trying alternative methods..." -ForegroundColor Yellow
    }
} else {
    Write-Host "SCP not found, checking for other tools..." -ForegroundColor Yellow
}

# Check for winscp.com
$winscpPath = "C:\Program Files (x86)\WinSCP\WinSCP.com"
if (Test-Path $winscpPath) {
    Write-Host "Using WinSCP..." -ForegroundColor Yellow
    
    # Upload client files
    $winscpScript = "C:\Users\arui\Desktop\Trea\winscp-client.txt"
    $winscpContent = @"
open sftp://${SERVER_USER}:${SERVER_PASSWORD}@${SERVER_IP}:${SERVER_PORT}/
lcd "C:\Users\arui\Desktop\Trea\client\dist"
cd ${SERVER_CLIENT_PATH}
put *
close
exit
"@
    Set-Content -Path $winscpScript -Value $winscpContent -Encoding ASCII
    
    & $winscpPath /script=$winscpScript
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Client uploaded via WinSCP!" -ForegroundColor Green
    }
    
    # Upload server file
    $winscpServerScript = "C:\Users\arui\Desktop\Trea\winscp-server.txt"
    $winscpServerContent = @"
open sftp://${SERVER_USER}:${SERVER_PASSWORD}@${SERVER_IP}:${SERVER_PORT}/
put "C:\Users\arui\Desktop\Trea\server\src\index.js" ${SERVER_JS_PATH}
close
exit
"@
    Set-Content -Path $winscpServerScript -Value $winscpServerContent -Encoding ASCII
    
    & $winscpPath /script=$winscpServerScript
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Server file uploaded!" -ForegroundColor Green
    }
    
    # Restart server
    Write-Host "Restarting server..." -ForegroundColor Yellow
    $restartScript = "C:\Users\arui\Desktop\Trea\winscp-restart.txt"
    $restartContent = @"
open sftp://${SERVER_USER}:${SERVER_PASSWORD}@${SERVER_IP}:${SERVER_PORT}/
call cd /root/server && pm2 restart index.js
close
exit
"@
    Set-Content -Path $restartScript -Value $restartContent -Encoding ASCII
    
    & $winscpPath /script=$restartScript
    
    Write-Host "Deployment complete!" -ForegroundColor Green
    exit 0
}

# Check for pscp (PuTTY)
$pscpPath = Get-Command pscp -ErrorAction SilentlyContinue
if (-not $pscpPath) {
    $pscpPath = "C:\Program Files (x86)\PuTTY\pscp.exe"
    if (Test-Path $pscpPath) {
        Write-Host "Using PuTTY pscp..." -ForegroundColor Yellow
        
        # Upload client
        & $pscpPath -P $SERVER_PORT -pw $SERVER_PASSWORD "C:\Users\arui\Desktop\Trea\client\dist\*" "${SERVER_USER}@${SERVER_IP}:${SERVER_CLIENT_PATH}"
        
        # Upload server
        & $pscpPath -P $SERVER_PORT -pw $SERVER_PASSWORD "C:\Users\arui\Desktop\Trea\server\src\index.js" "${SERVER_USER}@${SERVER_IP}:${SERVER_JS_PATH}"
        
        # Restart via plink
        $plinkPath = "C:\Program Files (x86)\PuTTY\plink.exe"
        if (Test-Path $plinkPath) {
            & $plinkPath -P $SERVER_PORT -pw $SERVER_PASSWORD "${SERVER_USER}@${SERVER_IP}" "cd /root/server && pm2 restart index.js"
        }
        
        Write-Host "Deployment complete!" -ForegroundColor Green
        exit 0
    }
}

Write-Host "No suitable deployment tool found. Please use WinSCP or FileZilla manually." -ForegroundColor Red
Write-Host @"
Manual deployment instructions:
1. Use WinSCP to connect to $SERVER_IP with user: $SERVER_USER, pass: $SERVER_PASSWORD
2. Upload C:\Users\arui\Desktop\Trea\client\dist\* to $SERVER_CLIENT_PATH
3. Upload C:\Users\arui\Desktop\Trea\server\src\index.js to $SERVER_JS_PATH
4. SSH to server and run: cd /root/server && pm2 restart index.js
"@ -ForegroundColor Cyan
