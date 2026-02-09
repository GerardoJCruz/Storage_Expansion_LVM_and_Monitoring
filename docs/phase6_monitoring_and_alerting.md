# Phase 6 - Monitoring & Alerting.

## Goal:

Automatically detect risky disk usage, leg the results, and alert before failure - without human intervention. 

## 1. Write disk usage monitoring logic

What the logic must answer: Is /data/logs-backup over the allowed usage threshold? 

The threshold define for this project is at 75%. This is the point where the alerting and the high usage logs will be trigger. In addition, the script will log daily a “Heartbeat” log based on the volume health. A “Critical” log will be log and a message will be broadcast when the volume reach the 90%. 

## 2. Logs result to a dedicated log file.

The logs will be store in /var/log/volume_monitor.log. This help to guarantee:

- Scripts should not print to nowhere.
- Logs = audit trail.
- Debugging depends on logs.

Destination directory:

```bash
/var/log/volume_monitor.log
```

Logging mindset

Every run should log:

- Timestamp
- Mount point
- Usage %
- Status

## 3. Trigger alerts when threshold exceeded.

For this project the “alert” counts as: 

- Log entry marked as Warning or Alert.
- Output to terminal when  run manually.

It’s not required yet:

- Send email
- Integrate Slack
- Use external services

Only alert when threshold is crossed and not every run to avoid make it too noisy. 

## 4. Automate execution (CRON )

Why cron is critical:

- It’s pure Linux
- Easy to break
- Easy to test understanding

Cron file: /etc/cron.d/sentinel-storage-monitor 

```bash
# Check Disk usage every 5 minutes for the cloud sentinel project.
*/5 * * * * root /usr/local/bin/monitor_storage.sh
```

## 5. Validation.

- Script runs manually without errors.
- Log file is written to
- Alert triggers when usage is high
- Cron executes the script.

How validate cron:

- Manual execution
- Log inspection
- Time-based verification

## Successful Criteria:

- Disk usage monitoring logic implemented
- Results logged to /var/log/volume_monitor.log
- Alerts trigger when usage exceeds 75%
- Script runs automatically via cron
- No manual intervention required.

## Phase 6  Summary:

Implement a robust  Phase 6 monitoring strategy by deploying a custom Bash script to /usr/local/bin that utilizes awk for precise usage tracking. The automation employs a dual-alerting system via wall broadcasts and persistent logging, managed through a modular /etc/cron.d/ configuration for professional, project-based organization.
