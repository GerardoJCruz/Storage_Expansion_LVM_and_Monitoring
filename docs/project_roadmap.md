# Hybrid Storage Expansion + LVM + Monitoring roadmap.

This is the big picture of the roadmap used to develop this project successfully from the beggining to the end. The purpose of this specific document is give you a general idea of the two main phases and the small stages taken in this project

- Phase 1 - Capacity Assessment.
    - Identify Current Disk Usage.
    - Determinate which data should move (logs, backups).
    - Define Alert threshold (e.g., 70-80%).
- Phase 2 - Cloud Storage Provisioning.
    - Provision new AWS block storage.
    - Attach it safely to cloud-sentinel-01.
    - Verify OS-level Detection.
- Phase 3 - Linux Storage Configuration.
    - Prepare the disk for LVM.
    - Create physical volume.
    - Create Volume Group.
    - Create logical volume sized for growth.
    - Format filesystem.
- Phase 4 - Mounting & Persistence
    - Create mount point.
    - Mount the filesystem.
    - Ensure it survives reboot.
    - Validate permissions.
- Phase 5 - Data Relocation.
    - Move selected data to new mount.
    - Update any service that depend on paths.
    - Validate services still function.
- Phase 6 - Monitoring & Alerting.
    - Write disk usage monitoring logic.
    - Log results to a dedicated log file.
    - Trigger alerts when threshold exceeded.
    - Automation execution.
- Phase 7 - Validation & Failure Testing.
    - Simulate high disk usage.
    - Confirm alerts trigger.
    - Confirm no service disruption.
    - Reboot and validate persistence.
