#!/bin/bash

# ==============================================================================
# SCRIPT: setup_storage.sh
# DESCRIPTION: Automates LVM configuration for Phase 3 (Cloud Sentinel Project)
# NOTE: Includes sanity checks, logging, and variable isolation.
# ==============================================================================

# Variables - Centrally managed for easy updates
TARGET_DISK="/dev/xvdf"
VG_NAME="vg_sentinel_data"
LV_NAME="lv_logs_backup"
LV_SIZE="25%VG"
FS_TYPE="xfs"

# Colors for better readability
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}Starting Phase 3: Linux Storage Automation...${NC}"

# 1. Initial check: check if the user is root?
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}Error: This script must be run with sudo/root privileges.${NC}"
   exit 1
fi

# 2. Verify disk: Does the disk exist?
if [ ! -b "$TARGET_DISK" ]; then
    echo -e "${RED}Error: Target disk $TARGET_DISK does not exist. Check EBS attachment.${NC}"
    exit 1
fi

# 3. Safety practice: Does the disk already have a signature?
if blkid "$TARGET_DISK" > /dev/null 2>&1; then
    echo -e "${RED}WARNING: $TARGET_DISK appears to contain data or LVM metadata. Aborting for safety.${NC}"
    exit 1
fi

# 4. LVM Creation in Layers: PV -> VG -> LV
echo "Creating Physical Volume..."
pvcreate "$TARGET_DISK" || { echo "PV creation failed"; exit 1; }

echo "Creating Volume Group: $VG_NAME..."
vgcreate "$VG_NAME" "$TARGET_DISK" || { echo "VG creation failed"; exit 1; }

echo "Creating Logical Volume: $LV_NAME..."
lvcreate -n "$LV_NAME" -l "$LV_SIZE" "$VG_NAME" -y || { echo "LV creation failed"; exit 1; }

# 5. Formatting the new LV
echo "Formatting $LV_NAME with $FS_TYPE..."
mkfs.$FS_TYPE "/dev/$VG_NAME/$LV_NAME"


# 6. Final verification commands
echo -e "${GREEN}Configuration Successful! Summary below:${NC}"
blkid "/dev/$VG_NAME/$LV_NAME"
lvdisplay 

echo -e "${GREEN}Phase 3 Complete.${NC}"
