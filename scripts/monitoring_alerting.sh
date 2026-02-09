#!/bin/bash

# =============================================================================================================================
# SCRIPT: monitor_storage.sh
# DESCRIPTION: Phase 6 - Monitoring and alerting script. 
# STRATEGY: Evaluate the /data/logs-backup Use%. Log and trigger alert if exceed threshol. 
#==============================================================================================================================

# Define Variables. 
CURRENT_USAGE=$(df -h /data/logs-backup/ | awk 'NR>1 {sub("%"," "); print $5}')
THRESHOLD=75
CRITICAL_THRESHOLD=90
MOUNT_POINT="/data/logs-backup"
LOG_FILE="/var/log/volume_monitor.log"
CURRENT_HOUR=$(date +%H:%M)

# 1. Alert logic (Triggered every time the usage goes high)
if [ "$CURRENT_USAGE" -ge "$THRESHOLD" ]; then
	echo "$(date) Alert: $MOUNT_POINT is at ${CURRENT_USAGE}%" >> "$LOG_FILE"

	# Create a broadcast message to all currently logged-in user's terminal.
	echo "High disk usage alert. Disk at ${CURRENT_USAGE}% capacity" | wall 

	# Future email and using AWS SNS alert integration. 

	# Evaluate if the volume is at critical usage (90%)
	if [ "$CURRENT_USAGE" -ge "$CRITICAL_THRESHOLD" ]; then
		echo "$(date) Alert: $MOUNT_POINT is at ${CURRENT_USAGE}%" >> "$LOG_FILE"
		echo "CRITICAL: High disk usage alert. Disk at ${CURRENT_USAGE}% capacity" | wall

		# Future email and using AWS SNS alert integration. 
	fi 
fi

# 2. Hearneat logic (Only logs the healty once a day at 08:00 AM)
if [[ "$CURRENT_HOUR" == 08:0* ]]; then
	echo "$(date) [HEARTBEAT] Monitor active. Volume healty at with usage at: ${CURRENT_USAGE}%" >> "$LOG_FILE"
fi 
