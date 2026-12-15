# AWS Automated Cloud Security Guardrails

## Project Overview

An event-driven cloud security solution that detects and
automatically remediates S3 public access configuration
drift across development and production lab environments.

## Architecture

```mermaid
flowchart TD
    A[S3 Configuration Change] --> B[AWS CloudTrail]
    B --> C[Amazon EventBridge]
    C --> D[AWS Lambda - Python]
    D --> E[S3 Security Controls Restored]
    D --> F[Amazon CloudWatch Logs]
    G[Terraform] -. Provisions .-> B
    G -. Provisions .-> C
    G -. Provisions .-> D
    G -. Provisions .-> E
    H[IAM Execution Role] -. Authorizes .-> D
```

## Technologies

- AWS S3
- AWS Lambda
- Amazon EventBridge
- AWS CloudTrail
- Amazon CloudWatch
- AWS IAM
- Terraform
- Python
- AWS CLI

## Security Controls

- S3 Block Public Access
- AES-256 server-side encryption
- Scoped Lambda remediation permissions
- Resource allowlisting
- Event-driven configuration drift detection
- Automated security remediation
- Centralized audit logging
- Post-remediation configuration verification

## Verified Results

| Metric | Result |
|---|---|
| AWS resources deployed | 18 |
| Lab environments | 2 |
| Remediation processing time | 458 ms |
| Lambda execution duration | 478.95 ms |
| Public access controls compliant | 4/4 |
| Remaining Terraform drift | Zero |
| Manual remediation required | None |

Processing time represents the remediation function's
execution, not total event-to-remediation latency.

## Testing and Validation

A controlled configuration change was introduced in the
development S3 bucket. CloudTrail recorded the API call,
EventBridge triggered Lambda, and the Python remediation
function restored the required security configuration.

CloudWatch logs confirmed successful remediation.
Terraform subsequently reported no configuration drift.
Production public access protections remained enabled.

## Security Engineering Objectives

- Automate cloud security enforcement
- Reduce manual remediation requirements
- Maintain infrastructure configuration consistency
- Improve auditability and security visibility
- Demonstrate self-healing cloud infrastructure

## Author

Fartun Mursal

## Testing and Validation Evidence

| Validation | Evidence |
|---|---|
| Infrastructure deployment | [View screenshot](evidence/01-infrastructure-deployment.png) |
| Security baseline | [View screenshot](evidence/02-security-baseline.png) |
| Controlled configuration drift | [View screenshot](evidence/04-configuration-drift.png) |
| Automated remediation | [View screenshot](evidence/05-automated-remediation.png) |
| Restored security controls | [View screenshot](evidence/06-security-controls-restored.png) |
| Zero remaining Terraform drift | [View screenshot](evidence/07-zero-configuration-drift.png) |
| Production environment validation | [View screenshot](evidence/08-production-validation.png) |

### Automated Remediation Results

- Remediation processing time: 458 milliseconds
- All four S3 public access block settings restored
- No remaining Terraform configuration drift
- Production lab environment remained compliant
