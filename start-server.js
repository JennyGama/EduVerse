const ssh2 = require('ssh2');

const config = {
  host: '8.135.66.50',
  port: 22,
  username: 'root',
  password: 'Ab123465'
};

console.log('Starting server...');

const conn = new ssh2.Client();

conn.on('ready', () => {
  console.log('Connected!\n');
  
  // Try to start the server
  conn.exec('cd /root/eduverse/server && PORT=5175 HOST=0.0.0.0 npx pm2 start src/index.js --name index.js', (err, stream) => {
    if (err) {
      console.error('Error:', err);
      conn.end();
      return;
    }
    
    let output = '';
    stream.on('data', (data) => { output += data.toString(); });
    stream.stderr.on('data', (data) => { output += data.toString(); });
    stream.on('close', () => {
      console.log('Start result:\n' + output);
      
      // Wait and check status
      setTimeout(() => {
        conn.exec('npx pm2 list', (err, stream) => {
          let status = '';
          stream.on('data', (data) => { status += data.toString(); });
          stream.stderr.on('data', (data) => { status += data.toString(); });
          stream.on('close', () => {
            console.log('\nPM2 Status:');
            console.log(status);
            conn.end();
          });
        });
      }, 3000);
    });
  });
});

conn.on('error', (err) => {
  console.error('Connection error:', err);
  process.exit(1);
});

conn.connect(config);
