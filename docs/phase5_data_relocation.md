# Phase 5 Data Relocation (DR & System Logs)

## Goal:

Move growing data to the new filesystem without breaking services and without losing logs. 

## Step to execute

## 1. Decide What to move:

Distinct data is being target to be moved, therefor a sub-directory strategy will be implemented. 

- Target A (DR): Local server backups currently in ~/backups
- Target B (Nginx): The nginx logs from /var/log/nginx
- Target C (tunnel_monitor.logs): The tunnel_monitor.logs located in /var/log/

## 2. Prepare the destination (The “Landing Zone”)

Create the “containers” with the permissions that mirror the sources exactly. This is to avoid permission conflicts between system services and the DR script. 

In the case of the disaster-recovery/ directory, the owner will be ec2-user to match the configuration in the local server (se-monitor-01) script and permit transfer the files directly from the local server to the new volume destination. 

## 3. Move the data (The “Safety-first” flow)

Enterprise-safe flow

1. Copy first. 
2. Verify contents. 
3. Rename old directory as backup. 
4. Replace with mount or symlink (depending on design)

This avoids downtime and give rollback. 

For this case rsync is used to ensure don’t lose metadata. 

Validation stop. Update the path in the local server script and run to ensure the “pass-through” permissions. 

For system logs nginx the next steps are taken:

- Initial sync while Nginx is running.
- Brief Service Stop to prevent log loss.
- Final Sync (catches the last few long entries).
- Backup the old (now empty) directory just in case.
- Create the Symlink: Link the new location to the old path.
- Restart the service.

Validate services still function:

- Check Nginx sudo systemctl stats nginx (should be active)
- Check Writing: ls -lh /var/log/nginx (The timestamps should update as traffic hits the site).

For tunnel_monitor.logs: 

Move the active log and all rotated archives (.gz files) to reclaim space on the root partition. 

Validation steps:

confirm the “plumbing” is working before closing the project. 

- check Symlink ls -l /var/log/tunnel_monitor.log (Should point to /data/…)
- Check Disk usage: df -h /data/logs-backup (confirm space is being used on the new drive)

## Successful Criteria.

- Selected log data moved to /data/logs-backup
- Ownership and permissions preserved.
- Services continue running normally.
- New logs are written to the new storage.
- Old data is safely retained or removed intentionally.

## Phase 5 summary:

Created a professional storage hierarchy by separating system logs and DR backups into  secure sub-directories on the new LVM Volume. Migrated high-growth logs using rsync to preserve metadata and implemented symbolic links to maintain service paths without configuration changes. Update the local DR script to target the new persistent mount point, ensuring seamless remote transfer.
![Data_Moved1](/images_and_topology/symlinks_and_data_moved.jpg)
![Data_Moved2](/images_and_topology/symlinks_and_data_moved_2.jpg)
