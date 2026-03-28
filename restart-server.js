const ssh2 = require('ssh2');

const config = {
  host: '8.135.66.50',
  port: 22,
  username: 'root',
  password: 'Ab123465'
};

console.log('Finding pm2 and restarting server...');

const conn = new ssh2.Client();

conn.on('ready', () => {
  console.log('Connected!\n');
  
  conn.exec('which pm2 || find /usr -name pm2 2>/dev/null || npm list -g pm2 2>/dev/null || ls -la /root/eduverse/server/node_modules/.bin/ 2>/dev/null', (err, stream) => {
    if (err) {
      console.error('Error:', err);
      conn.end();
      return;
    }
    
    let output = '';
    stream.on('data', (data) => { output += data.toString(); });
    stream.stderr.on('data', (data) => { output += data.toString(); });
    stream.on('close', () => {
      console.log('pm2 search result:\n' + output);
      
      // Try to restart using npx
      console.log('Trying to restart with npx...');
      conn.exec('cd /root/eduverse/server && npx pm2 restart index.js', (err, stream) => {
        let output2 = '';
        stream.on('data', (data) => { output2 += data.toString(); });
        stream.stderr.on('data', (data) => { output2 += data.toString(); });
        stream.on('close', () => {
          console.log('Restart result:\n' + output2);
          conn.end();
        });
      });
    });
  });
});

conn.on('error', (err) => {
  console.error('Connection error:', err);
  process.exit(1);
});

conn.connect(config);
