# Phase 2 - Cloud Storage Provisioning.

## Goal:

Make the new disk appear on the server (cloud-sentinel-01) without breaking anything. 

No formatting, no mounting. Just provision, attach and verify. 

## Steps:

## 1. Provision new AWS block storage (EBS)

What is created:

- Type: EBS Volume (block storage)
- Attachment: One EC2 instance → cloud-sentinel-01.

Key decisions: 

- Storage Size: Logs grow over time, approximately  between 10 to 20 GB are reasonable for the new storage. It must be bigger than current needs.
- Availability Zone (Critical): The EBS volume must be in the same AZ as cloud-sentinel-01. Otherwise, the volume cannot be attach.
- Volume Type: Performance is not the focus of this project, therefor the options gp3 or gp2 are fine.

## 2. Volume Attachment:

Once created, the disk exists, but Linux still knows nothing about it. 

An important concept to keep in mind: Despite AWS gives to the volume a device name suggestion (e.g., /dev/sdf), Linux may expose it differently (e.g., /dev/xvdf). Never assume the name is the same. 

## - The target EC2 instances (cloud-sentinel-01):
![EC2_Instance](/images_and_topology/ec2-instance.jpg)
## - Volume Created:
![Volume_Creation](/images_and_topology/volume_creation.jpg)
## - Volume Attached:
![Volume_Attach](/images_and_topology/volume_attach.jpg)
## 3. Verify OS-level detection.

To be able to integrate the new volume first answer this questions:

- Did Linux detect a new disk?
- What is its device name?
- Does it have partition already?
- Is it mounted? (it should NOT be).

The way Linux detects disk are:

- /dev/xvda → your root disk.
- /dev/xvdf, /dev/xvdb, etc. → additional disks.

Identify a new disk, with no filesystem and not mount point. 

## Commands used to recognize the new device.

- lsblk command: Used to see a tree-like view of all devices.

This command helps to identify a device that has no mount point listed and matches the size of the EBS volume just created: 

```bash
# Command 
[ec2-user@cloud-sentinel-01 ~]$ lsblk 

# Output
NAME      MAJ:MIN RM SIZE RO TYPE MOUNTPOINTS
xvda      202:0    0   8G  0 disk 
├─xvda1   202:1    0   8G  0 part /
├─xvda127 259:0    0   1M  0 part 
└─xvda128 259:1    0  10M  0 part /boot/efi
xvdf      202:80   0  30G  0 disk 
```

Linux detects the dive by the name /dev/xvdf with 30G and not mount point. The name assigned by Linux is different from the one suggested by AWS. 

- blkid command: is used to locate and print attributes (like UUIDs) for block devices.

Use this command is a good practice because in case it does return nothing for the new device name (/dev/xvdf), it confirms the volume is “raw” and contains no filesystem or data. This is a safe way to guarantee no overwrite an existing disk. 

```bash
# Command 
[ec2-user@cloud-sentinel-01 ~]$ sudo blkid

# Output
/dev/xvda128: SEC_TYPE="msdos" UUID="A1F2-F73A" BLOCK_SIZE="512" TYPE="vfat" PARTLABEL="EFI System Partition" PARTUUID="22...42"
/dev/xvda1: LABEL="/" UUID="49...48" BLOCK_SIZE="4096" TYPE="xfs" PARTLABEL="Linux" PARTUUID="30...96"
/dev/xvda127: PARTLABEL="BIOS Boot Partition" PARTUUID="48..e3"
```

The absent of the new device here (/dev/xvdf) confirm the new volume has no filesystem or data.  

- mount (optional): This command is typically used to attach filesystems, but run it  with no arguments  list every currently mounted device and its options, what makes it a great evaluation tool.

```bash
# Command
[ec2-user@cloud-sentinel-01 ~]$ mount

# Output: 
proc on /proc type proc (rw,nosuid,nodev,noexec,relatime)
bpf on /sys/fs/bpf type bpf (rw,nosuid,nodev,noexec,relatime,mode=700)
/dev/xvda1 on / type xfs (rw,noatime,seclabel,attr2,inode64,logbufs=8,logbsize=32k,sunit=1024,swidth=1024,noquota)
selinuxfs on /sys/fs/selinux type selinuxfs (rw,nosuid,noexec,relatime)
systemd-1 on /proc/sys/fs/binfmt_misc type autofs (rw,relatime,fd=33,pgrp=1,timeout=0,minproto=5,maxproto=5,direct,pipe_ino=13271)
/dev/xvda128 on /boot/efi type vfat (rw,noatime,fmask=0077,dmask=0077,codepage=437,iocharset=ascii,shortname=winnt,errors=remount-ro,x-systemd.automount)
tmpfs on /run/user/1000 type tmpfs (rw,nosuid,nodev,relatime,seclabel,size=98444k,nr_inodes=24611,mode=700,uid=1000,gid=1000)
```

This indicates the new volume is not mounted yet. 

## Green checks for this phase:

- A new block device exits.
- It is not mounted yet.
- It has no filesystem.
- It is not partitioned.
- Root disk remains untouched.

This is a good evaluation practice before moving to next phases. 

## Phase 2 Conclusion:

A new AWS EBS volume has been attached and visible to the OS as /dev/xvdf, currently unpartitioned unformatted, and not mounted.
