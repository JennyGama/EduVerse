@echo off
setlocal enabledelayedexpansion

set HOST=8.135.66.50
set USER=root
set PASS=Ab123465
set CLIENT_DIR=C:\Users\arui\Desktop\Trea\client\dist
set SERVER_FILE=C:\Users\arui\Desktop\Trea\server\src\index.js

echo ========================================
echo Deploy to %HOST%
echo ========================================

echo.
echo [1/2] Upload client files...
echo.

(
echo open %HOST%
echo %USER%
echo %PASS%
echo binary
echo cd /var/www/eduverse/
echo lcd "%CLIENT_DIR%"
echo prompt
echo mput *
echo bye
) > ftp_temp.txt

ftp -s:ftp_temp.txt

echo.
echo [2/2] Upload server index.js...
echo.

(
echo open %HOST%
echo %USER%
echo %PASS%
echo binary
echo cd /root/server/src/
echo put "%SERVER_FILE%"
echo bye
) > ftp_temp.txt

ftp -s:ftp_temp.txt

del ftp_temp.txt 2>nul

echo.
echo Done!
echo Please run on server: cd /root/server ^&^& pm2 restart index.js
pause
