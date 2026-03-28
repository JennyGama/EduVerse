const ssh2 = require('ssh2');
const fs = require('fs');
const path = require('path');

const config = {
  host: '8.135.66.50',
  port: 22,
  username: 'root',
  password: 'Ab123465'
};

const clientDir = path.join(__dirname, 'client', 'dist');
const serverFile = path.join(__dirname, 'server', 'src', 'index.js');

const SERVER_BASE = '/root/eduverse/';  // Project is in /root/eduverse
const SERVER_CLIENT_PATH = SERVER_BASE + 'client/dist/';
const SERVER_SERVER_PATH = SERVER_BASE + 'server/src/';

console.log('='.repeat(50));
console.log('Connecting to server...');
console.log('='.repeat(50));

const conn = new ssh2.Client();

conn.on('ready', () => {
  console.log('Connected!\n');
  
  conn.sftp((err, sftp) => {
    if (err) {
      console.error('SFTP error:', err);
      conn.end();
      process.exit(1);
      return;
    }
    
    console.log('[1/2] Uploading client files...');
    uploadNewFiles(sftp);
  });
});

function uploadNewFiles(sftp) {
  const files = [];
  
  function walkDir(dir, baseDir) {
    const items = fs.readdirSync(dir);
    items.forEach(item => {
      const fullPath = path.join(dir, item);
      const stat = fs.statSync(fullPath);
      if (stat.isDirectory()) {
        walkDir(fullPath, baseDir);
      } else {
        const remotePath = SERVER_CLIENT_PATH + path.relative(baseDir, fullPath).replace(/\\/g, '/');
        files.push({ local: fullPath, remote: remotePath });
      }
    });
  }
  
  walkDir(clientDir, clientDir);
  
  let uploaded = 0;
  if (files.length === 0) {
    console.log('No client files found!');
    conn.end();
    process.exit(1);
    return;
  }
  
  files.forEach(file => {
    console.log(`  Uploading: ${path.basename(file.local)} -> ${file.remote}`);
    sftp.fastPut(file.local, file.remote, (err) => {
      if (err) console.error(`  Error: ${err.message}`);
      uploaded++;
      if (uploaded === files.length) {
        console.log('  Client files uploaded!\n');
        uploadServerFile(sftp);
      }
    });
  });
}

function uploadServerFile(sftp) {
  console.log('[2/2] Uploading server index.js...');
  console.log(`  Local: ${serverFile}`);
  console.log(`  Remote: ${SERVER_SERVER_PATH}index.js`);
  
  sftp.fastPut(serverFile, SERVER_SERVER_PATH + 'index.js', (err) => {
    if (err) {
      console.error('  Error uploading server file:', err);
    } else {
      console.log('  Server file uploaded!\n');
    }
    
    sftp.end();
    
    // Restart server
    console.log('Restarting server...');
    conn.exec('cd /root/eduverse/server && pm2 restart index.js', (err, stream) => {
      if (err) {
        console.error('Error restarting:', err);
        conn.end();
        process.exit(1);
        return;
      }
      
      let output = '';
      stream.on('data', (data) => { output += data.toString(); });
      stream.stderr.on('data', (data) => { output += data.toString(); });
      stream.on('close', () => {
        console.log(output);
        console.log('\n==================================================');
        console.log('Deployment complete!');
        console.log('Visit http://8.135.66.50/ to verify');
        console.log('==================================================');
        conn.end();
        process.exit(0);
      });
    });
  });
}

conn.on('error', (err) => {
  console.error('Connection error:', err);
  process.exit(1);
});

conn.connect(config);
