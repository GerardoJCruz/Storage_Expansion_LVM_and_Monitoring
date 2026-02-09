#!/bin/bash

# ==============================================================================
# SCRIPT: relocate_data.sh
# DESCRIPTION: Phase 5 - Data Relocation & Symlinks
# STRATEGY: Sync -> Stop Service -> Final Sync -> Symlink -> Restart
# ==============================================================================

# Variables
DATA_ROOT="/data/logs-backup"
DR_DEST="$DATA_ROOT/disaster-recovery"
SYS_LOG_DEST="$DATA_ROOT/system-logs"
NGINX_DEST="$SYS_LOG_DEST/nginx"
TUNNEL_DEST="$SYS_LOG_DEST/tunnel-monitor"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}Starting Phase 5: Data Relocation...${NC}"

# 1. Check the Root
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}Error: Run as root/sudo.${NC}"
   exit 1
fi

# 2. Prepare the new "containers" with the same permissions
echo "Creating subdirectories and setting permissions..."
mkdir -p "$DR_DEST" "$NGINX_DEST" "$TUNNEL_DEST"

# Set DR folder to match the files transfering.
chown ec2-user:ec2-user "$DR_DEST"
chmod 750 "$DR_DEST"

# Set System for nginx and tunnel_monitor.log files
chown -R root:root "$SYS_LOG_DEST"
chmod 755 "$SYS_LOG_DEST"

# 3. Relocarte the backups
if [ -d "/home/ec2-user/backups" ]; then
    echo "Syncing DR Backups..."
    rsync -avzh /home/ec2-user/backups/ "$DR_DEST/"
else
    echo "Note: /home/ec2-user/backups not found, skipping sync."
fi

# 4. Relocate nginx following safety steps
if [ -d "/var/log/nginx" ] && [ ! -L "/var/log/nginx" ]; then
    echo "Relocating Nginx logs..."
    # Initial Sync
    rsync -avzhX /var/log/nginx/ "$NGINX_DEST/"
    
    # Service stop and final Sync
    systemctl stop nginx
    rsync -avzhX --delete /var/log/nginx/ "$NGINX_DEST/"
    
    # Create a Symlink
    mv /var/log/nginx /var/log/nginx.old
    ln -s "$NGINX_DEST" /var/log/nginx
    
    systemctl start nginx
    echo -e "${GREEN}Nginx relocation complete.${NC}"
else
    echo "Note: Nginx logs already relocated or directory missing."
fi

# 5. Relocate the tunnel_monitor.log files
if [ -f "/var/log/tunnel_monitor.log" ] && [ ! -L "/var/log/tunnel_monitor.log" ]; then
    echo "Relocating Tunnel Monitor logs..."
    rsync -avzh /var/log/tunnel_monitor.log* "$TUNNEL_DEST/"
    rm /var/log/tunnel_monitor.log*
    ln -s "$TUNNEL_DEST/tunnel_monitor.log" /var/log/tunnel_monitor.log
    echo -e "${GREEN}Tunnel logs relocation complete.${NC}"
fi

# 6. Verify the success of the data moved. 
echo -e "${GREEN}--- Final Validation ---${NC}"
ls -l /var/log/nginx /var/log/tunnel_monitor.log
df -h "$DATA_ROOT"
systemctl is-active nginx

echo -e "${GREEN}Phase 5 Complete.${NC}"
