# Phase 3 - Linux Storage Configuration (LVM)

## Goal:

Turn a raw disk into a flexible,  growable storage using LVM. Moving in different layers: Disk → PV → VG → LV → Filesystem. 

The ground rules before touching anything are: 

- New disk identify: /dev/xvdf
- It is not mounted.
- it is not formatted.

## Steps:

## 1. Create the Physical Volume (PV).

Creating the PV we’re making the disk be usable by LVM. 

Verify the Creation

There are three levels of verification, going from a quick summary to a detailed report:

- pvs: The "Quick Look." Shows a concise table of all PVs.
- pvscan: Scans all disks for PVs and shows how they relate to Volume Groups.
- pvdisplay: The "Deep Dive." Shows the exact size, UUID (Universal Unique Identifier), and Physical Extent (PE) details.

## 2. Create the Volume Group (VG)

Why VGs are necessary?

They pool storage, allow future expansion and decouple disk from filesystems. 

Naming Convention: vg_sentinel_data (descriptive and professional)

Verify the Result

You can verify the creation and check the available "pool" of storage using:

- vgs: Provides a quick summary (Name, number of PVs, and total size).
- vgdisplay: Provides the full details, including the PE Size (Physical Extents), which are the "building blocks" of LVM storage.

Success criteria: 

- VG exists
- Shows total size
- Free space is available (important for growth)

## 3. Create the Logical Volume (LV)

Why LVs matter? 

This is the virtual disk to be formatted, mounted and monitored. 

Naming Convention: lv_logs_backup

Sized for growth: Do not used or consume 100% immediately unless justified. 

Key Flags for the "Admin Mindset":

- n: Sets the Name (lv_logs_backup).
- L: Sets a Fixed Size (e.g., -L 5G).
- l (lowercase): Sets a Percentage (e.g., -l 50%VG ).

## 4. Format the filesystem.

Filesystem choice: XFS. 

Why XFS is the “Standard” choice?

- Default for Red Hat: XFS is the default filesystem for RHEL 7, 8 and 9.
- Performance: It handles large files and high-concurrency metadata operations execptionally well (Perfect for a “Cloud Sentinel” receiving constant logs).
- Expansion: You can grow an XFS filesystem while it is mounted (online), which fits the “No Downtime” requirement perfectly. Note: You cannot shrink XFS, only grow it.

Verification: 

Use the command blkid to confirm the filesystem was created successfully without mounting. 

```bash
sudo blkid /dev/vg_sentinel_data/lv_logs_backup
```

Expected output: You should see TYPE=”xfs” along side with a unique UUID. (The UUID is used later for /etc/fstab configuration)

Success criteria: 

- Filesystem exists.
- UUID is assigned.
- Still not mounted yet.

## Phase 3 Conclusion:

The EBS volumes was initialized as a Physical Volume and pooled it into a Volume Group to create an elastic storage container. From this pool, a Logical Volume was carved out, providing a virtual disk that can grow alongside your data. Finally, an XFS filesystem was applied, transforming the virtual space into a structured environment ready to safely host the system logs.
