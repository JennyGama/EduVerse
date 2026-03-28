@echo off
chcp 65001 >nul
echo.
echo ========================================
echo   部署到 8.135.66.50
echo ========================================
echo.

set SERVER_IP=8.135.66.50
set SERVER_USER=root
set SERVER_PORT=22

echo [1/3] 上传服务端 index.js...
echo.

scp -P %SERVER_PORT% "C:\Users\arui\Desktop\Trea\server\src\index.js" %SERVER_USER%@%SERVER_IP%:/root/server/src/
if %errorlevel% neq 0 (
    echo.
    echo 上传失败！请检查网络连接
    pause
    exit /b 1
)

echo.
echo [2/3] 上传客户端文件到 /var/www/eduverse/...
echo.

scp -r -P %SERVER_PORT% "C:\Users\arui\Desktop\Trea\client\dist\*" %SERVER_USER%@%SERVER_IP%:/var/www/eduverse/
if %errorlevel% neq 0 (
    echo.
    echo 上传失败！请检查网络连接
    pause
    exit /b 1
)

echo.
echo [3/3] 重启服务器服务...
echo.

ssh %SERVER_USER%@%SERVER_IP% -p %SERVER_PORT% "cd /root/server && pm2 restart index.js"

echo.
echo ========================================
echo   部署完成！
echo ========================================
echo.
echo 访问 http://%SERVER_IP% 验证
echo.
pause
