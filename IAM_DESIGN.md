# IAM Design – Least Privilege & Separation of Duties

This document describes how IAM access is designed to support day-to-day productivity while minimizing blast radius and risk in a security-sensitive B2B SaaS environment.

The core principles are:
- Least privilege by default
- No shared accounts
- Named identities with MFA
- Clear separation between humans, applications, and automation
- Auditability over convenience

---

## 1. DevOps / Platform Engineer (Human Access)

### Day-to-day permissions
As a DevOps / Platform engineer, my regular access is intentionally limited to what is needed to operate and improve the platform safely:

- Read access to:
  - CloudWatch logs and metrics
  - ECS service status and task health
  - RDS and ElastiCache metadata (not data)
- Ability to:
  - Apply Terraform changes via reviewed pull requests
  - Manage CI/CD configuration
  - Inspect IAM roles and policies (read-only in production)
- Administrative access in **staging** for faster iteration and testing

### What requires elevated or break-glass access
Certain actions are intentionally gated behind temporary or audited access:

- Direct modification of production IAM policies
- Deletion or replacement of production databases
- Changes to organization-level security controls (e.g. SCPs, root settings)

These actions require:
- Temporary elevation (time-boxed role assumption)
- MFA
- Clear audit trail
- In some cases, a second reviewer (two-person rule)

The goal is to make risky actions possible when needed, but never invisible or routine.

---

## 2. Backend Application Engineers

### What access they need
Application engineers need enough access to be productive without risking infrastructure integrity:

- Read access to:
  - Application logs and metrics
  - ECS service status
  - Staging environment resources
- Ability to:
  - Deploy to staging via CI/CD
  - Trigger rebuilds or redeploys through approved pipelines
- Optional, controlled read-only access to production data for debugging or analytics (see SECURITY_NOTES)

### What they explicitly do NOT need
To reduce blast radius, backend engineers do not have:

- Direct IAM modification rights
- Production admin permissions
- Direct access to production secrets
- SSH or direct access to compute infrastructure
- Ability to deploy to production outside the CI/CD pipeline

This avoids the “everyone is admin” anti-pattern while still enabling fast development.

---

## 3. CI/CD System (Automation)

### Identity model
The CI/CD system (e.g. GitHub Actions) uses:
- A dedicated IAM role
- Short-lived credentials via role assumption
- No long-lived access keys
- Separate roles per environment

### Staging vs Production permissions

**Staging CI/CD role**
- Can deploy application changes automatically
- Can update ECS services and task definitions
- Can read required secrets for deployment
- Used for continuous validation and fast feedback

**Production CI/CD role**
- More restricted
- Deployment requires:
  - Protected branch (e.g. `main`)
  - Explicit approval step
- Can only:
  - Deploy approved artifacts
  - Update specific ECS services
- Cannot modify IAM, networking, or databases

### Auditability
All deployments:
- Go through version-controlled pipelines
- Are logged and traceable to a commit, author, and timestamp
- Provide visibility to the CTO and the team

There is no supported path for “deploying from a laptop with admin keys”.

---

## Summary

This IAM design ensures:
- Humans are empowered but constrained
- Automation is powerful but scoped
- Production access is intentional, auditable, and rare
- The blast radius of mistakes or compromise is minimized

With more time, this design could be extended with:
- Organization-level guardrails (SCPs)
- Just-in-time access tooling
- Automated IAM policy validation and drift detection
