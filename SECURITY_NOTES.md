# Security Notes – Secrets and Production Data Access

This document outlines how secrets and production data access are handled in a way that
supports debugging and operations while minimizing the risk of leaks or accidental damage.

The guiding principles are:
- Secrets are never stored in code or CI configuration
- Humans rarely need direct access to secrets or production data
- All sensitive access is time-bound, auditable, and intentional

---

## 1. Secrets Management

### Where secrets live
- Application secrets (database credentials, API keys, tokens) are stored in a managed secret
  service such as:
  - AWS Secrets Manager, or
  - AWS SSM Parameter Store (SecureString)
- Secrets are encrypted at rest using cloud-managed KMS keys.

### How applications retrieve secrets
- Applications do **not** use embedded credentials.
- API and worker tasks assume an **application runtime IAM role**.
- That role is granted read access only to the specific secrets it needs.
- Secrets are fetched at runtime and injected as environment variables or configuration values.

### Human access to secrets
- Engineers do not have routine read access to production secrets.
- Secret rotation is handled by:
  - Automation, or
  - A small, trusted group with elevated access
- Any manual access to secrets is:
  - Rare
  - Logged
  - Reviewed

This avoids the common failure mode of secrets spreading via chat tools, logs, or local files.

---

## 2. Production Database Access

### Default access model
- The production PostgreSQL database is **not directly accessible** from the internet.
- Only application components within private subnets can connect.
- Humans do not have permanent write access to production databases.

### Read vs write access
- The application uses a dedicated database role with limited privileges.
- Read-only access is used for:
  - Debugging
  - Analytics
  - Reporting
- Write access is restricted to application workflows.

### Debugging production issues
When production data insight is required:
- Engineers use:
  - Read-only database roles, or
  - Predefined, audited queries and dashboards
- Access is:
  - Time-limited
  - Logged
  - Approved when necessary

Direct modification of production data is avoided whenever possible.

---

## 3. Analytics and Reporting Access

- Analytics users and tools connect using:
  - Separate read-only database credentials
  - Views or replicas where possible
- Sensitive fields can be masked or excluded.
- This prevents analytics workloads from impacting application performance or data integrity.

---

## 4. Logging and Audit Trails

The system is expected to produce and retain logs for:

- Application logs (API and worker)
- Infrastructure events (deployments, scaling, failures)
- IAM activity (role assumptions, permission changes)
- Database access events

These logs support:
- Incident response
- Security reviews
- Compliance and post-mortems

Alerts are configured for:
- Unusual access patterns
- Repeated authentication failures
- High-risk IAM changes

---

## Summary

This security approach ensures:
- Secrets are centrally managed and rarely exposed
- Production data access is deliberate and controlled
- Debugging is possible without unsafe shortcuts
- Every sensitive action leaves an audit trail

With more time, this could be strengthened with:
- Automated secret rotation
- Database access proxies
- Periodic access reviews and security drills
