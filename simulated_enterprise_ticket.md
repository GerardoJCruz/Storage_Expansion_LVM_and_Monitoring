Example Enterprise Ticket

Ticket ID: INC-2025-0147
Priority: Medium
System: cloud-sentinel-01
Reported by: Security Operations

Issue Summary:
The cloud sentinel server is approaching disk capacity limits due to increased log retention and backup synchronization.

Business Impact:
If disk space is exhausted, log ingestion and backup transfers may fail, reducing visibility during security incidents.

Request:
- Expand available storage without downtime
- Implement monitoring and alerting for disk utilization
- Ensure changes align with standard Linux storage practices

Constraints:

- On-prem resources are limited
- Cloud resources are approved
- Solution must be auditable and documented
