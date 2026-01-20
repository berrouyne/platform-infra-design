# CI/CD Design – Secure Deployment and Blast Radius Reduction

This document describes a simple but secure CI/CD workflow for deploying the API and background worker while avoiding unsafe deployment practices.

The design prioritizes:
- No laptop-based deploys
- Clear separation between staging and production
- Auditability and visibility
- Controlled blast radius and safe rollback

---

## 1. High-Level Deployment Flow

The system follows a standard, easy-to-reason-about flow:

Pull Request → main branch → staging → production

### Pull Requests
- All changes are introduced via pull requests.
- Required checks run on every PR:
  - Unit tests
  - Linting / formatting
  - Build validation (container image builds)
- No infrastructure or application changes are merged without review.

### Main Branch
- Merging to `main` represents an approved, deployable state.
- The main branch is protected:
  - No direct pushes
  - At least one reviewer required
  - CI must be green

---

## 2. Staging Deployment

### Trigger
- Automatic on merge to `main`

### What happens
1. CI builds container images for:
   - API
   - Worker
2. Images are tagged with:
   - Commit SHA
   - Optional semantic version
3. Images are pushed to a container registry.
4. The pipeline assumes the **staging CI/CD IAM role**.
5. ECS services in staging are updated to use the new images.

### Why staging is automated
- Fast feedback for developers
- Early detection of runtime issues
- No human bottleneck for non-production changes

Failures in staging block promotion to production.

---

## 3. Production Deployment

### Trigger
- Manual approval step after successful staging deployment

### Controls
- Separate CI/CD role for production
- Explicit approval required (e.g. GitHub Actions environment protection)
- Only artifacts that passed through staging can be deployed

### What happens
1. CI assumes the **production CI/CD IAM role**.
2. ECS services are updated with the previously built images.
3. Deployment is observable via:
   - ECS service events
   - Application metrics and logs

There is no supported path to deploy to production outside the pipeline.

---

## 4. Rollback Strategy

Rollbacks are intentionally simple and fast:

- Re-deploy the previous known-good image
- Triggered via:
  - CI/CD UI
  - Reverting a commit and redeploying
- No in-place debugging or SSH access required

This approach favors:
- Immutable deployments
- Predictable recovery
- Low operational stress during incidents

Feature flags can further reduce risk for high-impact changes.

---

## 5. Access Control and Safety Guarantees

### Preventing laptop-based deploys
- No long-lived AWS credentials on developer machines
- Developers cannot assume deployment roles
- Only CI/CD can deploy to staging or production

### Environment separation
- Separate IAM roles for staging and production
- Separate Terraform state and infrastructure
- Accidental cross-environment deploys are prevented by design

---

## 6. Visibility and Auditability

The CI/CD system provides:
- A complete history of:
  - What was deployed
  - When it was deployed
  - Who approved it
- Traceability from production state back to:
  - Git commit
  - Pull request
  - Reviewer

This gives the CTO and the team confidence without requiring manual oversight.

---

## 7. Optional Example (Pseudo GitHub Actions)

```yaml
on:
  push:
    branches: [main]

jobs:
  deploy-staging:
    steps:
      - run: tests
      - run: build-and-push-images
      - run: deploy-to-staging

  deploy-production:
    needs: deploy-staging
    environment: production
    steps:
      - run: deploy-to-production
```

This snippet is illustrative only; the key idea is separation of duties and controlled promotion.

---

## Summary

This CI/CD design:
- Eliminates unsafe manual deploys
- Enforces least privilege through scoped roles
- Keeps staging fast and production safe
- Provides strong auditability and rollback paths

With more time, this could be extended with:
- Canary deployments
- Automated smoke tests post-deploy
- Deployment metrics and SLO-based alerts
