# 3. Install and configure Gitea
echo "Installing and configuring Gitea..."
install_if_needed "gitea"

# 3.1 Stop Gitea service for configuration
echo "Stopping Gitea service for configuration..."
sudo snap stop gitea

# 3.2 Create necessary directories
echo "Creating Gitea directories..."
sudo mkdir -p /var/snap/gitea/common/{data,log,custom/conf}
sudo chown -R root:root /var/snap/gitea/common/
sudo chmod -R 755 /var/snap/gitea/common/

# 3.3 Generate and store secrets
echo "Generating Gitea secrets..."
sudo mkdir -p /etc/gitea/
GITEA_SECRET_KEY=$(openssl rand -hex 16)
GITEA_INTERNAL_TOKEN=$(openssl rand -hex 10)
echo "GITEA_SECRET_KEY=$GITEA_SECRET_KEY" | sudo tee /etc/gitea/secrets.env
echo "GITEA_INTERNAL_TOKEN=$GITEA_INTERNAL_TOKEN" | sudo tee -a /etc/gitea/secrets.env
sudo chmod 600 /etc/gitea/secrets.env

# 3.4 Configure systemd to load secrets
echo "Configuring systemd for Gitea..."
sudo mkdir -p /etc/systemd/system/snap.gitea.gitea.service.d/
echo "[Service]
EnvironmentFile=/etc/gitea/secrets.env" | sudo tee /etc/systemd/system/snap.gitea.gitea.service.d/override.conf

# 3.5 Create app.ini config file
echo "Creating Gitea configuration file..."
sudo tee /var/snap/gitea/common/conf/app.ini > /dev/null <<EOL
APP_NAME = agentf
RUN_USER = git
RUN_MODE = prod

[server]
SSH_DOMAIN       = localhost
DOMAIN           = localhost
HTTP_PORT        = 3000
ROOT_URL         = http://localhost:3000/
SSH_PORT         = 2222
LFS_START_SERVER = true
LFS_CONTENT_PATH = /var/snap/gitea/common/data/lfs
OFFLINE_MODE     = false

[repository]
ROOT = /var/snap/gitea/common/data/gitea-repositories

[database]
DB_TYPE  = sqlite3
PATH     = /var/snap/gitea/common/data/gitea.db
LOG_SQL  = false

[log]
ROOT_PATH = /var/snap/gitea/common/log
MODE      = file
LEVEL     = Info

[security]
INSTALL_LOCK = true
SECRET_KEY  = $GITEA_SECRET_KEY
INTERNAL_TOKEN = $GITEA_INTERNAL_TOKEN
EOL

# 3.6 Create install-lock to skip web installer
echo "Creating install-lock..."
sudo touch /var/snap/gitea/common/custom/conf/install-lock

# 3.7 Reload and restart Gitea
echo "Restarting Gitea with new configuration..."
sudo systemctl daemon-reload
sudo snap restart gitea

# 3.8 Configure firewall
echo "Configuring firewall for Gitea..."
sudo ufw enable
sudo ufw allow 2222/tcp
sudo ufw allow 3000/tcp
sudo ufw reload

# 3.9 Enable Gitea to start on boot
echo "Enabling Gitea to start on boot..."
sudo snap set gitea

# 3.10 Verify installation
echo "Verifying Gitea installation..."
sleep 10  # Wait for Gitea to start

# Check if database was created
if [ -f "/var/snap/gitea/common/data/gitea.db" ]; then
    echo "Gitea database created successfully."
else
    echo "Warning: Gitea database not found. Check logs for errors."
    sudo tail -n 20 /var/snap/gitea/common/log/gitea.log
fi

# Check if Gitea is accessible
if curl -s -o /dev/null -I -w "%{http_code}" http://localhost:3000 | grep -q "200"; then
    echo "Gitea is running and accessible at http://localhost:3000"
else
    echo "Warning: Gitea is not responding. Check status with: sudo snap logs gitea"
fi

# Check SSH access
if ssh -o BatchMode=yes -o ConnectTimeout=5 -p 2222 git@localhost echo "SSH access verified" 2>/dev/null; then
    echo "Gitea SSH access verified on port 2222"
else
    echo "Warning: Gitea SSH access failed. Check configuration."
fi