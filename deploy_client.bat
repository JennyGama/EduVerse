@echo off
set PASSWORD=Ab123465
set HOST=8.135.66.50
set USER=root

echo ========================================
echo 部署客户端文件到服务器
echo ========================================

echo 上传客户端文件...
echo open %HOST%> deploy_temp.scr
echo user %USER% %PASSWORD%>> deploy_temp.scr
echo binary>> deploy_temp.scr
echo cd /var/www/eduverse/>> deploy_temp.scr
echo delete *.*>> deploy_temp.scr
echo mput *.html>> deploy_temp.scr
echo mput assets\>> deploy_temp.scr
echo bye>> deploy_temp.scr

echo ========================================
echo 上传服务器端 index.js
echo ========================================

echo open %HOST%> deploy_server.scr
echo user %USER% %PASSWORD%>> deploy_server.scr
echo binary>> deploy_server.scr
echo cd /root/server/src/>> deploy_server.scr
echo put index.js>> deploy_server.scr
echo bye>> deploy_server.scr

echo 完成! 请手动执行:
echo   cd /root/server ^&^& pm2 restart index.js
pause
