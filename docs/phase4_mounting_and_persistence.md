# Phase 4 - Mounting & Persistence.

## Goal:

Make the new LVM filesystem available at a predictable path and keep it mounted after reboot.  No data movement yet. 

## Steps of execution

## 1. Create the mount point

Key concept to remember: A filesystem needs a block device (the LV ) and a directory to attach to (mount point). 

Naming: the mount  point for this new volume is named 

```bash
/data/logs-backup
```

What to verify before moving forward?

- Does /data exist?
- If not, should we create it?
- who should own this path?

The mount points are empty directories before mounting. 

The -p flag is a “best practice” - it ensures that if /data doesn’t exits yet, the command creates it instead of throwing an error. 

The mindset check:

1. Is it empty? A mount point should be an empty “room”. If you mount a disk to a folder that already contains files, those files become invisible (hidden) until the disk is unmounted. 
2. Who owns it? Since this is for system logs and backups, the directory should usually be owned by root. Check permissions with ls -ld /data/logs-backups
3. The “Ghost” Directory: Until the mount command is run, this directory lives on the 8GB root partition (8GB for this project in specific). Only after the mount does it point to it point to your new EBS volume.  

## 2. Mount the filesystem (temporary).

Why temporary first? 

Because /etc/fstab mistakes can break boots.  So the best and safer flow is: Mount manually → Verify → Only then make it persistent. 

Questions to answer before moving forward? 

- What is the full  LV path?
- Which command mounts filesystems?
- How do you verify it worked?

Run the mount command using the full device path. In LVM, the path follows the /dev/mapper/ or /dev/VG_NAME/_LV_NAME convention. Using the /dev/mapper/ path in the commands and scripts is generally consider the recommended choice, and it aligns perfectly with how the kernel identifies the volume. 

## The verification (How to know it worked)

Three commands used to verify the state of the system:

1. findmnt /data/logs-backup: This is the modern way to check. If it returns the device and filesystem type (XFS), the mount is active. 
2. df -h: A new line entry for /data/logs-backup should appear now. It will show its own capacity (e.g., 7.5G), confirming it is no longer consuming space from the root (/) partition. 
3. mount | grep logs-backup: This shows the mount options (like rw for read/write), confirming the filesystem is healthy. 

Why skip /etc/fstab for now? 

Editing /etc/fstab is the “Point of No Return.” If a mistake is make like a typo in that file (like a misspelled UUID or mount point), the system may fail to boot (entering Emergency Mode). 

By mounting manually first:

1. The filesystem is proved as a valid. 
2. The mount point is proved as existing. 
3. The LVM stack is proved as active. 

If the mount command fails, the error message stays in the terminal - it doesn’t crash the server. This is the definition of Safe System Administration. 

## 3. Ensure it survives reboot (fstab)

Thinking process: 

ask yourself the following questions.

- How do I get the filesystem UUID?

The command blkid’s output provides many information along side the UUID. 

- What format does /etc/fstab expect?

The file expect six columns. example: 

UUID=999-99fdf8-d8f88df8fd8-8f88s-f8fdf /data/logs-backup xfs defaults 0 0 

- Column 4 (defaults): This include rw, suid, dev, exec, auto, nouser, and async.
- Column 5 (Dump): Set to 0 (we aren’t using the dump utility).
- Column 6 (Fsck): Set to 0 for XFS, as XFS handles its own consistency checks at amount.
- What happens if I make a typo?

The “Emergency Preventer” Test. 

Never reboot to test fstab. Instead, use the “Fake Mount” command. 

First, unmount you manual mount. sudo unmount /data/logs-bakcup 

Then, tell the system to mount everything listed in fstab: sudo mount -a

The Golden Rule: If mount -a returns nothing, you succeeded. If it throws an error, fix it immediately before you log out or reboot. If you reboot with an error in fstab, the instance will hang. 

## 4. Validate Permissions.

Since this volume will eventually house the logs, its permissions must allow the logging  services (like rsyslog or nginx) to work. If the permissions are wrong, the services will fail to start because they “Permission Denied” when trying to write a log. 
Due the new volume will contain system logs, the ownership most be assigned to root. 

Successful Criteria:

- /data/logs-backup exits
- LV is mounted there.
- Entry exists in /etc/fstab using UUID.
- mount -a works with no errors.
- Permissions are intentionally set.

## Phase 4 Conclusion:

Mounted a new LVM logical volume at /data/logs-backup, configured persistent mounting using UUIDs in /etc/fstab, and validated filesystem availability and permissions across reboots.
