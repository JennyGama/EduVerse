# 部署脚本 - 使用 WebClient 上传
$remotePath = "/root/server/src/index.js"
$localPath = "C:\Users\arui\Desktop\Trea\server\src\index.js"

# 上传到服务器 (需要验证FTP是否可用)
try {
    # 首先尝试SFTP方式
    $session = New-Object WinSCP.Session
    $sessionOptions = New-Object WinSCP.SessionOptions
    $sessionOptions.Protocol = [WinSCP.Protocol]::Sftp
    $sessionOptions.HostName = "8.135.66.50"
    $sessionOptions.UserName = "root"
    $sessionOptions.Password = "Ab123465"
    $sessionOptions.SshHostKeyFingerprint = "ssh-rsa 2048 xxxxxx"
    
    $session.Open($sessionOptions)
    $session.PutFiles($localPath, $remotePath)
    $session.Close()
    Write-Host "上传成功!"
} catch {
    Write-Host "SFTP方式失败，尝试其他方法..."
}
