# Project: Hybrid Storage Expansion + LVM + Monitoring 
Note: This project is built over a previous Linux Hybrid Infrastructure Lab. 

## Cover Skills:

## Linux Skills:
- Storage, partitions, LVM. 
- Mounting & persistence.
- Monitoring & troubleshooting.
- Services & configuration files. 

## AWS Skills:
- EBS. 
- EC2 volume attachment. 
- Cost aware cloud usage. 


##Goal: Expanded system storage using LVM backed by AWS EBS and implemented disk usage alerting. 
- Expand system storage using AWS-backed block storage.
- Manage storage using LVM. 
- Relocate data safely to the new volume.
- Monitor disk usage.
- Trigger alerts when thresholds are exceeded. 

## Naming Conventions:
Based on predictable, enterprise-style naming.
Storage:
- Volume Group:
	vg_sentinel_data
- Logical Volume:
	lv_logs_backup
- Mount Point:
	/data/logs-backup

Scripts:
- Directory:
	/usr/local/sbin/
- Script name:
	monitor_storage.sh

Cron:
- File:
	/etc/cron.d/sentinel-storage-monitor

## Project Diagram:

![Project_Diagram](/images_and_topology/project_diagram.png)
