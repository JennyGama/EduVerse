const ssh2 = require('ssh2');

const config = {
  host: '8.135.66.50',
  port: 22,
  username: 'root',
  password: 'Ab123465'
};

console.log('Checking server directories...');

const conn = new ssh2.Client();

conn.on('ready', () => {
  console.log('Connected!\n');
  
  // List root directory
  conn.exec('ls -la /', (err, stream) => {
    if (err) {
      console.error('Error:', err);
      conn.end();
      return;
    }
    
    let output = '';
    stream.on('data', (data) => { output += data.toString(); });
    stream.stderr.on('data', (data) => { output += data.toString(); });
    stream.on('close', () => {
      console.log('/ contents:\n' + output);
      
      // List root directory contents
      conn.exec('ls -la /root/', (err, stream) => {
        let output2 = '';
        stream.on('data', (data) => { output2 += data.toString(); });
        stream.stderr.on('data', (data) => { output2 += data.toString(); });
        stream.on('close', () => {
          console.log('/root/ contents:\n' + output2);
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
