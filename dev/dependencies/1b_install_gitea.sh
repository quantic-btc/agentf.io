# Download and install Gitea
sudo snap install gitea


# Gitea will be available at http://localhost:3000. This is the install program. I run it 
# site title --> agentf
# Repository Root Path --> /var/snap/gitea/common/data/gitea-repositories
# Git LFS Root Path --> /var/snap/gitea/common/data/lfs
# Run As Username --> git # not root for security 
# Server Domain --> localhost
# SSH Server Port --> 22
# Gitea HTTP Listen Port --> 3000
# Gitea Base URL --> http://localhost:3000/
# Log Path --> /var/snap/gitea/common/log
# Enables Udpate Checker

# Stop the Gitea service:
sudo snap stop gitea


# 
sudo mkdir -p /var/snap/gitea/common/custom/conf/

# Edit the Gitea config file:
sudo nano /var/snap/gitea/common/custom/conf/app.ini

# paste 1c_gitea.ini
# Modify keys, hard writing at first, and secured root protocol after


# Manually create SQLite
sudo mkdir -p /var/snap/gitea/common/{data,log,custom/conf}
sudo chown -R root:root /var/snap/gitea/common/
sudo chmod -R 755 /var/snap/gitea/common/

#3. Set Up Environment Variables for Secrets
sudo mkdir -p /etc/gitea/


#A. Generate Secrets
GITEA_SECRET_KEY=$(openssl rand -hex 16)
GITEA_INTERNAL_TOKEN=$(openssl rand -hex 10)
#B. Store Secrets Securely
echo "GITEA_SECRET_KEY=$GITEA_SECRET_KEY" | sudo tee /etc/gitea/secrets.env
echo "GITEA_INTERNAL_TOKEN=$GITEA_INTERNAL_TOKEN" | sudo tee -a /etc/gitea/secrets.env
sudo chmod 600 /etc/gitea/secrets.env
#C. Configure systemd to Load Secrets
sudo mkdir -p /etc/systemd/system/snap.gitea.gitea.service.d/
echo "[Service]
EnvironmentFile=/etc/gitea/secrets.env" | sudo tee /etc/systemd/system/snap.gitea.gitea.service.d/override.conf

#4. Create install-lock
sudo touch /var/snap/gitea/common/custom/conf/install-lock

#5. Restart Gitea
sudo systemctl daemon-reload
sudo snap restart gitea

#6. Manually Initialize the Database
Since Snap doesn’t expose the gitea binary directly, we’ll force initialization by temporarily enabling the web installer:

#7Firewall: Ensure port 2222 is open:
sudo ufw allow 2222


#8. Verify the Installation
#A. Check for gitea.db
ls -la /var/snap/gitea/common/data/
#(Should show gitea.db.)
#B. Check Logs
sudo tail -f /var/snap/gitea/common/log/gitea.log
#C. Test Access
curl -I http://localhost:3000
ssh -p 2222 git@localhost




#Remove install-lock:
sudo rm /var/snap/gitea/common/custom/conf/install-lock


#Restart Gitea:
sudo snap restart gitea





# Activate gitea when starting:
sudo snap set gitea daemon=true


