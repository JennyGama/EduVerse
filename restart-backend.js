const ssh2 = require('ssh2');

const config = {
  host: '8.135.66.50',
  port: 22,
  username: 'root',
  password: 'Ab123465'
};

console.log('Restarting backend server...');

const conn = new ssh2.Client();

conn.on('ready', () => {
  console.log('Connected!\n');
  
  // Stop existing PM2 process first
  conn.exec('cd /root/eduverse/server && npx pm2 stop index.js 2>/dev/null; npx pm2 delete index.js 2>/dev/null', (err, stream) => {
    let output = '';
    stream.on('data', (data) => { output += data.toString(); });
    stream.stderr.on('data', (data) => { output += data.toString(); });
    stream.on('close', () => {
      console.log('Stopped existing process...\n');
      
      // Start server
      console.log('Starting server...');
      conn.exec('cd /root/eduverse/server && PORT=5175 HOST=0.0.0.0 npx pm2 start src/index.js --name index.js --interpreter node', (err, stream) => {
        let output2 = '';
        stream.on('data', (data) => { output2 += data.toString(); });
        stream.stderr.on('data', (data) => { output2 += data.toString(); });
        stream.on('close', () => {
          console.log(output2);
          
          // Check status
          setTimeout(() => {
            conn.exec('npx pm2 list', (err, stream) => {
              let status = '';
              stream.on('data', (data) => { status += data.toString(); });
              stream.stderr.on('data', (data) => { status += data.toString(); });
              stream.on('close', () => {
                console.log('\n=== PM2 Status ===');
                console.log(status);
                conn.end();
              });
            });
          }, 2000);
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
