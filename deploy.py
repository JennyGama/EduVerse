#!/usr/bin/env python3
import paramiko
import os
import sys

# 服务器配置
host = '8.135.66.50'
port = 22
username = 'root'
password = 'Ab123465'

# 本地文件
local_client_dir = r'C:\Users\arui\Desktop\Trea\client\dist'
server_index_js = r'C:\Users\arui\Desktop\Trea\server\src\index.js'

def main():
    print("=" * 50)
    print("Connecting to server...")
    print("=" * 50)
    
    try:
        # 创建SSH客户端
        transport = paramiko.Transport((host, port))
        transport.connect(username=username, password=password)
        sftp = paramiko.SFTPClient.from_transport(transport)
        
        print("Connected!")
        print()
        
        # 上传客户端文件
        print("[1/2] Uploading client files to /var/www/eduverse/...")
        try:
            sftp.stat('/var/www/eduverse')
        except:
            print("  Creating directory...")
            sftp.mkdir('/var/www/eduverse')
        
        # 删除旧文件
        try:
            for item in sftp.listdir('/var/www/eduverse'):
                try:
                    sftp.remove('/var/www/eduverse/' + item)
                except:
                    pass
        except:
            pass
        
        # 上传新文件
        for root, dirs, files in os.walk(local_client_dir):
            rel_path = os.path.relpath(root, local_client_dir)
            if rel_path != '.':
                remote_dir = '/var/www/eduverse/' + rel_path.replace('\\', '/')
                try:
                    sftp.stat(remote_dir)
                except:
                    sftp.mkdir(remote_dir)
            
            for file in files:
                local_file = os.path.join(root, file)
                if rel_path == '.':
                    remote_file = '/var/www/eduverse/' + file
                else:
                    remote_file = '/var/www/eduverse/' + rel_path.replace('\\', '/') + '/' + file
                
                print(f"  Uploading: {file}")
                sftp.put(local_file, remote_file)
        
        print()
        
        # 上传服务器文件
        print("[2/2] Uploading server index.js to /root/server/src/")
        remote_index = '/root/server/src/index.js'
        sftp.put(server_index_js, remote_index)
        print("  Uploaded!")
        
        sftp.close()
        transport.close()
        
        print()
        print("=" * 50)
        print("Upload complete!")
        print("=" * 50)
        print()
        print("Please restart server:")
        print("  cd /root/server && pm2 restart index.js")
        
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()
