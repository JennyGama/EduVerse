const ssh2 = require('ssh2');
const fs = require('fs');
const path = require('path');

const config = { host: '8.135.66.50', port: 22, username: 'root', password: 'Ab123465' };
const clientDir = path.join(__dirname, 'client', 'dist');
const SERVER_CLIENT = '/root/eduverse/client/dist/';

console.log('Uploading client dist...');

const conn = new ssh2.Client();
conn.on('ready', () => {
  conn.sftp((err, sftp) => {
    if (err) { console.error('SFTP error:', err); conn.end(); return; }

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
      console.log(`  ${path.basename(f.local)}`);
      sftp.fastPut(f.local, f.remote, err => { if (err) console.error('ERR:', err.message); done++; if (done === files.length) { sftp.end(); console.log('Done! (Ctrl+F5 to refresh)'); conn.end(); } });
    });
    if (files.length === 0) { sftp.end(); conn.end(); }
  });
});
conn.on('error', err => { console.error(err); process.exit(1); });
conn.connect(config);
