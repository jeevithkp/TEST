#!/bin/bash

# Update Ubuntu packages
apt-get update -y
apt-get upgrade -y

# Install required packages
apt-get install -y curl

# Install Node.js 22.x and NPM
curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
apt-get install -y nodejs

# Create application directory
mkdir -p /opt/nodejs-app

cd /opt/nodejs-app

# Create package.json
cat <<EOF > package.json
{
  "name": "sample-nodejs-app",
  "version": "1.0.0",
  "description": "Sample Node.js application on AWS EC2",
  "main": "app.js",
  "scripts": {
    "start": "node app.js"
  },
  "dependencies": {
    "express": "^5.1.0"
  }
}
EOF

# Create Node.js application
cat <<'EOF' > app.js

const express = require('express');

const app = express();
const port = 3000;

app.get('/', (req, res) => {
    res.send(`
        <html>
        <head>
            <title>AWS Node.js Application</title>
        </head>
        <body>
            <h1>Welcome to AWS EC2! I'm Learning AWS</h1>
            <h2>Node.js Application Successfully Deployed</h2>
            <p>Operating System: Ubuntu</p>
            <p>Application: Node.js + Express</p>
            <p>Deployment: EC2 User Data</p>
        </body>
        </html>
    `);
});

app.get('/health', (req, res) => {
    res.status(200).json({
        status: 'UP',
        application: 'Node.js'
    });
});

app.listen(port, '0.0.0.0', () => {
    console.log(`Application running on port ${port}`);
});

EOF

# Install application dependencies
npm install

# Create systemd service
cat <<'EOF' > /etc/systemd/system/nodejs-app.service
[Unit]
Description=Sample Node.js Application
After=network.target

[Service]
Type=simple
WorkingDirectory=/opt/nodejs-app
ExecStart=/usr/bin/node /opt/nodejs-app/app.js
Restart=always
RestartSec=5
User=root

[Install]
WantedBy=multi-user.target
EOF

# Enable and start application
systemctl daemon-reload
systemctl enable nodejs-app
systemctl start nodejs-app

# Save installation completion status
echo "Node.js application deployment completed" \
> /var/log/nodejs-deployment-status.log
