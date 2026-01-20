# Terraform Structure

This directory contains the Infrastructure-as-Code for the platform, written in Terraform.

- `modules/` defines reusable building blocks (network, compute, data, IAM).
- `envs/` contains environment entry points (staging and production) that wire modules together.
- Each environment is isolated via separate configuration and state.
- The focus is on clarity, least privilege, and blast-radius reduction rather than full production detail.

The configuration is intentionally minimal and may not be directly applied.
