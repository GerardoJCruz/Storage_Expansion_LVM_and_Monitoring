#!/bin/bash

# ==============================================================================
# SCRIPT: verify_configuration.sh
# DESCRIPTION: Phase 7 - Stress testing and verification
# STRATEGY: Simulate High memory -> Test services -> Clean Simulation -> Reboot
# ==============================================================================

MOUNT_POINT="/data/logs-backup"
TEST_FILE="$MOUNT_POINT/test_stress_file"
MONITOR_SCRIPT="/usr/local/bin/monitor_storage.sh"

# 1. Simulate high usage (for 7.5G total, create 6G to pass the 75%)
echo "SImulating 80% Disk Usage"
sudo fallocate -l 6G "$TEST_FILE"
df -h "$MOUNT_POINT"

# 2. Trigger Monitor Script Manually
echo "Triggering Alerting System"
sudo "$MONITOR_SCRIPT"

# 3. Check logs for success
echo "Verify Log Entries"
tail -n 2 /var/log/volume_monitor.log

# 4. Cleanup
echo "Cleaning up Test Data"
sudo rm "$TEST_FILE"

echo "The Validation completed"

echo "Consult the terminal history for the 'wall' broadcast message."
