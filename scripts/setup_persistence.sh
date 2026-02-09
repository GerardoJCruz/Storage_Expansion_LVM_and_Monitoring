#!/bin/bash

# ==============================================================================
# SCRIPT: setup_persistence.sh
# DESCRIPTION: Phase 4 - Mounting & Persistence for LVM Volume
# STRATEGY: Manual Mount -> Verification -> FSTAB Persistence -> Emergency Test
# ==============================================================================

# Variables
VG_NAME="vg_sentinel_data"
LV_NAME="lv_logs_backup"
LV_PATH="/dev/mapper/${VG_NAME}-${LV_NAME}"
MOUNT_POINT="/data/logs-backup"
FSTAB_FILE="/etc/fstab"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}Starting Phase 4: Mounting & Persistence...${NC}"

# 1. Verify Root
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}Error: Run as root/sudo.${NC}"
   exit 1
fi

# 2. Create the mount ponit
echo "Creating directory: $MOUNT_POINT..."
mkdir -p "$MOUNT_POINT"

# 3. Mount the volume temporarly
echo "Performing initial manual mount..."
if mount "$LV_PATH" "$MOUNT_POINT"; then
    echo -e "${GREEN}Manual mount successful.${NC}"
else
    echo -e "${RED}Error: Mount failed. Check if LV exists and is formatted.${NC}"
    exit 1
fi

# 4. Set up the persistence configuration in /etc/fstab file
echo "Configuring persistence in $FSTAB_FILE..."

# Get the UUID and save it to a variable.
UUID=$(blkid -s UUID -o value "$LV_PATH")

if [ -z "$UUID" ]; then
    echo -e "${RED}Error: Could not retrieve UUID for $LV_PATH.${NC}"
    exit 1
fi

# Backup fstab before editing. This is for safety and best practices. 
cp "$FSTAB_FILE" "${FSTAB_FILE}.bak"

# Verify if the entry already exits, this to prevent duplicates. 
if grep -q "$UUID" "$FSTAB_FILE"; then
    echo "Entry already exists in fstab. Skipping append."
else
    echo "Appending UUID=$UUID to $FSTAB_FILE..."
    echo "UUID=$UUID  $MOUNT_POINT  xfs  defaults  0  0" >> "$FSTAB_FILE"
fi

# 5. Preventing Test to avoid errors on Rebooting. 
echo "Testing fstab integrity..."
umount "$MOUNT_POINT"
mount -a

if mountpoint -q "$MOUNT_POINT"; then
    echo -e "${GREEN}FSTAB validation passed! Volume is mounted.${NC}"
else
    echo -e "${RED}CRITICAL ERROR: mount -a failed to mount the volume.${NC}"
    # Restore backup if it failed
    mv "${FSTAB_FILE}.bak" "$FSTAB_FILE"
    exit 1
fi

# 6. Validate the permissions 
echo "Setting permissions for the volume"
chown root:root "$MOUNT_POINT"
chmod 755 "$MOUNT_POINT"

# Final Summary
echo -e "${GREEN}--- Success Criteria Met ---${NC}"
findmnt "$MOUNT_POINT"
ls -ld "$MOUNT_POINT"
echo -e "${GREEN}Phase 4 Complete.${NC}"
