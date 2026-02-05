# Phase 1 - Capacity Assessment.

This phase responds to the question: What is filling the disk, where is it happening, and when should we be alerted before it becomes a problem?

##Step 1: Identify current disk usage (What is full).
Goal
Understand:

- Which filesystems exist.
- How full they are.
- Which one is at risk.

## Filesystem status and home directory usage:

1. First command run: df -h

```bash
# Command used.
[ec2-user@cloud-sentinel-01 ~]$ df -h

# Output:
Filesystem      Size  Used Avail Use% Mounted on
devtmpfs        4.0M     0  4.0M   0% /dev
tmpfs           481M     0  481M   0% /dev/shm
tmpfs           193M  456K  192M   1% /run
/dev/xvda1      8.0G  2.2G  5.8G  27% /
tmpfs           481M     0  481M   0% /tmp
/dev/xvda128     10M  1.3M  8.7M  13% /boot/efi
tmpfs            97M     0   97M   0% /run/user/1000

```

What this tell me

- One main root filesystem.
- Total size is 8GB.
- Only 27% used -> no immediate danger. (Simulating high usage)
- No separate partitions for /var, /home, /log,etc.
This shows some fragile points; Logs, backups, and system files all share in /, therefore if logs grow, they can take down the entire OS.
1. Second command run: du -h

```bash
# Command:
[ec2-user@cloud-sentinel-01 ~]$ du -h

# Output:
4.0K	./.ssh
732K	./backups
796K	.

```

Command execution lecture:

- User data is tiny.
- No pressure coming from /home
- Backups here are minimal (for now.)
Based on the observation is concluded that home directories are not the problem. System data is.

## Step 2: Determinate which data should move (Why is it growing?)

Goal:
Identify growth-heavy, low-risk data to relocate.
Common candidates:

- Logs: Grow constantly, rarely read.
- Backups: Large, predictable, safe to isolate.
- Cache/temp: Can explode unexpectedly.

Answer to this questions:

- What data is critical to keep.
- What data is critical to not lose.
- What data can be moved without breaking the OS.

Identifying Grow candidates:
Inspect /var is always a good practice due it contains variable data as logs, spool files, databases, caches. These one grow without constantly.
Data identify inside /var/log:

```bash
# Command run:
[ec2-user@cloud-sentinel-01 ~]$ ls /var/log/

# Output:
README  btmp           cloud-init-output.log  dnf.log      hawkey.log-20260125  lastlog  sa        tunnel_monitor.log              tunnel_monitor.log-20260204.gz
amazon  btmp-20260201  cloud-init.log         dnf.rpm.log  hawkey.log-20260201  nginx    sssd      tunnel_monitor.log-20260202.gz  tunnel_monitor.log-20260205.gz
audit   chrony         dnf.librepo.log        hawkey.log   journal              private  tallylog  tunnel_monitor.log-20260203.gz  wtmp

```

What stands out immediately.

- journal/
- audit/
- nginx/
- Rotated logs (*.gz)
- Custom logs:
    - tunnel_monitor.log
    - tunnel_monitor.log-YYYYMMDD.gz
    Take away: the logs are already being rotated what means they grow regularly, they are important and they will continue growing. This make the logs predictable growth and perfect candidates for relocation.

## Step 3: Defining alert threshold.

Goal: Decide before disaster happens.
The logic behind:

- 90% is too late.
- 50% is noisy.
- Enterprises usually alert between 70-80%.

The concluded risk here is / (root filesystem) because a single disk means single failure domain.
Alert threshold:
Given a small root disk (8G) and logs that grow quietly, the recommended threshold is 75%.
This provides enough buffer to react before services fail, without being too noisy.

Phase 1 - Final summary.
The system currently runs on a single 8 GB root filesystem with no immediate capacity issue, however, logs under /var/log/ directory can represent predictable growth that could consume disk space over time. TO mitigate risk, log data will be relocated to a dedicated storage and disk usage monitoring will trigger alerts at 75% utilization.
