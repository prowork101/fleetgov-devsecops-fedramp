
# FleetGov DevSecOps FedRAMP


## Overview

FleetGov is a defense fleet readiness management application developed to demonstrate cloud engineering, DevSecOps, infrastructure automation, security compliance, and observability.

The project integrates automated application delivery, containerized workloads, cloud infrastructure provisioning, security monitoring, and compliance evidence collection within an AWS cloud architecture.


## Technologies

- **Application:** Python, FastAPI, Pytest

- **Cloud Infrastructure:** AWS, Amazon ECS, AWS Fargate, Amazon ECR, VPC, Application Load Balancer

- **Infrastructure as Code:** Terraform (HCL)

- **Containers:** Docker, Amazon ECS

- **CI/CD:** GitLab CI/CD, GitHub Actions

- **Security:** Amazon GuardDuty, Trivy, Semgrep, Checkov, OWASP ZAP, SAST, SCA, DAST

- **Observability:** Amazon CloudWatch, CloudWatch Logs

- **Automation:** Python, GitHub Actions, AWS OIDC

- **Compliance Alignment:** FedRAMP, NIST 800-53, FISMA


## Architecture

**Application Architecture**

User → Application Load Balancer → Amazon ECS Fargate → Python FastAPI → Fleet Readiness Dashboard

**Infrastructure Automation**

Terraform → AWS VPC → Public Subnets → Application Load Balancer → Amazon ECS → Amazon ECR

**DevSecOps Pipeline**

Source Commit → Terraform Validation → Linting → Unit Testing → Static Analysis → Container Build → Security Scanning → Dynamic Testing → Verification → Compliance Evidence → Deployment

**Container Deployment**

GitLab CI/CD → Docker Build → Amazon ECR → Amazon ECS Fargate

**Security and Observability**

GitHub Actions → Python Automation → AWS Security Monitoring → Compliance Evidence → Security Reports

Amazon CloudWatch → Application Logs → Infrastructure Monitoring → Operational KPIs


## Implementation

- Developed a Python FastAPI application supporting aircraft readiness, maintenance tracking, and fleet operational reporting.

- Provisioned AWS infrastructure using modular Terraform configurations.

- Containerized the application using Docker and integrated Amazon ECS Fargate for workload deployment.

- Configured Amazon ECR for container image storage and management.

- Implemented a multi stage GitLab DevSecOps pipeline supporting infrastructure validation, application testing, security scanning, container builds, compliance evidence, and controlled deployment.

- Integrated Semgrep, Checkov, Trivy, and OWASP ZAP for application and infrastructure security testing.

- Incorporated GitHub Actions for infrastructure automation and operational monitoring.

- Configured Amazon CloudWatch for centralized application logging and infrastructure observability.

- Designed security monitoring and compliance evidence collection aligned with FedRAMP, NIST 800-53, and FISMA.

- Established operational KPIs for aircraft readiness, fleet availability, maintenance activity, application reliability, and infrastructure performance.


## Business Case

- FleetGov demonstrates how cloud infrastructure, DevSecOps automation, and security monitoring can support a modern defense fleet readiness management platform.

- The architecture emphasizes secure application delivery, infrastructure reliability, automated security validation, and operational efficiency.

- Fleet readiness dashboards provide visibility into aircraft availability, maintenance requirements, operational status, and fleet performance.

- The project connects cloud engineering and federal security practices with measurable operational outcomes while demonstrating infrastructure automation, continuous security testing, and centralized monitoring.
