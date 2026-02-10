# Phase 7 Validation & Failure Testing.

## Goal:

Prove the system behaves correctly under stress, survives reboot, and does not disrupt services. 

## 1. Simulated Stress Test (The “Fallocate” Method)

Fallocate is used because is faster and more efficient. It pre-allocates space instantly without waiting for disk I/O. 

The strategy: We know the volume capacity. To hit the 75% threshold, calculate the a number to reach that capacity (e.g., volume 7.5GB, data needed for the 75% is about 5.7GB). 

- Verification: Run script: sudo /usr/local/bin/monitor_storage.sh
- Expectation: The terminal should immediately pop a wall message, and /var/log/volume_monitor.log should record the alert.

## 2. Critical Failure Test (the 90 push)
- Expectation: Should be able to see two alerts: The standard 75% warning and the 90% CRITICAL broadcast.

![High_usage_testing](/images_and_topology/high_space_usage_testing.jpg)

## 3. Service Continuity & Cleanup

While the disk still “full”, verify the services aren’t breaking. 

- Check tunnel script: tail -f /var/log/tunnel_monitor.log (This only logs failed ssh tunneling connections)
- Action: If entries are still appearing, symlink and permissions are perfect.

![Services_Continuity](/images_and_topology/service_continuity.jpg)

Cleanup (Crucial, don’t skip this part)

## 4. The final proof: The persistence reboot:

Reboot the system: 

```bash
sudo reboot
```

Post-Reboot Checklist:

1. Mount df -h /data/logs-backup (Should be mounted automatically via /etc/fstab).
2. Symlink: ls -l /var/long/tunnel_monitor.log (Should still pointing to the new disk)
3. Cron: Cat /var/log/volume_monitor.log (Check if a new heartbeat or log entry appeard).
4. Permissions: ls -l /data/logs-backup/disaster-recovery (Should still be owned by ec2-user).

![Successful_Checklist](/images_and_topology/successful_checklist.jpg)

## Phase 7 Summary

Validated system resilience by simulating a 93% storage saturation event; confirmed that dual-threshold alerts triggered correctly via broadcast and logging without service interruption. Verify 100% persistence of LVM mount, symlinks, and monitoring automation across a full system reboot.
