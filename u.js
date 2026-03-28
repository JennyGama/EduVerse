const ssh2 = require('ssh2');
const fs = require('fs');
const path = require('path');

const config = { host: '8.135.66.50', port: 22, username: 'root', password: 'Ab123465' };
const clientDir = path.join(__dirname, 'client', 'dist');
const SERVER_CLIENT = '/root/eduverse/client/dist/';

const conn = new ssh2.Client();
conn.on('ready', () => {
  conn.sftp((err, sftp) => {
    const files = [];
    function walkDir(dir, baseDir) {
      const items = fs.readdirSync(dir);
      items.forEach(item => {
        const fullPath = path.join(dir, item);
        const stat = fs.statSync(fullPath);
        if (stat.isDirectory()) walkDir(fullPath, baseDir);
        else {
          const remotePath = SERVER_CLIENT + path.relative(baseDir, fullPath).replace(/\\/g, '/');
          files.push({ local: fullPath, remote: remotePath });
        }
      });
    }
    walkDir(clientDir, clientDir);
    let done = 0;
    files.forEach(f => {
      sftp.fastPut(f.local, f.remote, err2 => { if (err2) console.error('ERR:', err2.message); done++; if (done === files.length) { sftp.end(); conn.end(); console.log('Done! Ctrl+F5'); } });
    });
  });
});
conn.on('error', err => { console.error(err); process.exit(1); });
conn.connect(config);
