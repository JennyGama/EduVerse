const ssh2 = require('ssh2');
const conn = new ssh2.Client();
conn.on('ready', () => {
  console.log('Connected! Restarting server...\n');

  conn.exec(
    'cd /root/eduverse/server && PORT=80 HOST=0.0.0.0 npx pm2 stop index.js 2>/dev/null; npx pm2 delete index.js 2>/dev/null; PORT=80 HOST=0.0.0.0 npx pm2 start src/index.js --name index.js --interpreter node',
    (e, stream) => {
      let o = '';
      stream.on('data', d => (o += d));
      stream.stderr.on('data', d => (o += d));
      stream.on('close', () => {
        console.log(o);
        setTimeout(() => {
          conn.exec('npx pm2 list', (e2, s2) => {
            let o2 = '';
            s2.on('data', d => (o2 += d));
            s2.on('close', () => {
              console.log('\n=== Server Status ===');
              console.log(o2);
              console.log('\nhttp://8.135.66.50/ should now have all features active!');
              conn.end();
            });
          });
        }, 2000);
      });
    }
  );
});
conn.on('error', err => console.error(err));
conn.connect({ host: '8.135.66.50', port: 22, username: 'root', password: 'Ab123465' });
