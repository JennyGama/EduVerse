const ssh2 = require('ssh2');
const fs = require('fs');
const path = require('path');

const config = { host: '8.135.66.50', port: 22, username: 'root', password: 'Ab123465' };
const clientDir = path.join(__dirname, 'client', 'dist');
const serverFile = path.join(__dirname, 'server', 'src', 'index.js');
const SERVER_BASE = '/root/eduverse/';
const SERVER_CLIENT = SERVER_BASE + 'client/dist/';
const SERVER_SERVER = SERVER_BASE + 'server/src/';

console.log('='.repeat(50));
console.log('Uploading client + server...');
console.log('='.repeat(50));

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
      console.log(`  [client] ${path.basename(f.local)} -> ${f.remote}`);
      sftp.fastPut(f.local, f.remote, err => { if (err) console.error('    ERR:', err.message); done++; if (done === files.length) uploadServer(); });
    });
    if (files.length === 0) uploadServer();

    function uploadServer() {
      console.log('\n[server] Uploading index.js...');
      sftp.fastPut(serverFile, SERVER_SERVER + 'index.js', err => {
        if (err) console.error('  ERR:', err);
        else console.log('  Done!');
        sftp.end();

        console.log('\nRestarting server...');
        conn.exec('cd /root/eduverse/server && PORT=80 HOST=0.0.0.0 npx pm2 stop index.js 2>/dev/null; npx pm2 delete index.js 2>/dev/null; PORT=80 HOST=0.0.0.0 npx pm2 start src/index.js --name index.js', (err, stream) => {
          let out = '';
          stream.on('data', d => out += d);
          stream.stderr.on('data', d => out += d);
          stream.on('close', () => {
            console.log(out);
            setTimeout(() => {
              conn.exec('npx pm2 list', (e2, s2) => {
                let o2 = '';
                s2.on('data', d => o2 += d);
                s2.on('close', () => {
                  console.log('\n' + o2);
                  console.log('\n==================================================');
                  console.log('Deployment complete!');
                  console.log('==================================================');
                  conn.end();
                });
              });
            }, 2000);
          });
        });
      });
    }
  });
});
conn.on('error', err => { console.error(err); process.exit(1); });
conn.connect(config);
