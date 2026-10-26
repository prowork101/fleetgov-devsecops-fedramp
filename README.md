
# FleetGov | FedRAMP DevSecOps CI/CD Pipeline

## Overview

FleetGov is an enterprise DevSecOps project demonstrating a multi-stage GitLab CI/CD pipeline integrating GitHub, AWS, Terraform, Python, FastAPI, and Docker to automate application testing, security scanning, infrastructure validation, and software delivery. The project incorporates shift-left security, container vulnerability scanning, artifact management, manual approval gates, and automated compliance evidence generation aligned with selected FedRAMP Moderate and NIST SP 800-53 security controls.

## Project Structure

```text
fleetgov-devsecops-fedramp/
├── .github/
│   └── workflows/
│       ├── terraform.yml
│       ├── terraform-apply.yml
│       ├── terraform-destroy.yml
│       ├── drift-detection.yml
│       ├── monitoring.yml
│       ├── monitoring-deploy.yml
│       └── cost-monitoring.yml
├── app/
│   ├── tests/
│   ├── Dockerfile
│   └── requirements.txt
├── terraform/
│   ├── environments/
│   │   └── dev/
│   │       ├── backend.tf
│   │       ├── versions.tf
│   │       ├── providers.tf
│   │       └── main.tf
│   └── modules/
├── .gitlab-ci.yml
├── .trivyignore.yaml
├── README.md
└── .gitignore
```

## Technologies

- AWS
- Terraform
- GitHub
- GitLab CI/CD
- Python
- FastAPI
- Docker
- Amazon ECS Fargate
- Application Load Balancer
- GitLab Container Registry
- Semgrep
- GitLab Secret Detection
- pip-audit
- Trivy
- Ruff
- pytest
- GitLab DAST
- NIST SP 800-53
- FedRAMP Moderate

## Architecture

```text
GitHub Repository
        |
        v
GitLab CI/CD Pipeline
        |
        v
Continuous Integration
        |
        +-- Commit
        +-- Static Analysis
        +-- Build
        +-- Unit Test
        +-- Container Scan
        +-- Artifact Repository
        |
        v
Continuous Delivery
        |
        +-- Configuration
        +-- Deployment
        +-- Dynamic Analysis
        +-- Monitoring
        |
        v
Compliance Evidence
```

### AWS Infrastructure Architecture

```text
Internet
   |
   v
Internet Gateway
   |
   v
Application Load Balancer
(Public Subnets)
   |
   v
Target Group
   |
   v
Amazon ECS Fargate
(Private Subnets)
   |
   v
FleetGov Application
```

## Implementation Steps

### Step 1: Configure Source Control

Configure GitHub as the primary source repository and integrate GitLab for automated CI/CD execution.

Tasks:

- Create and organize the GitHub repository.
- Configure Git authentication.
- Establish GitHub-to-GitLab repository synchronization.
- Configure automated pipeline triggers.
- Maintain application and infrastructure source code.

### Step 2: Implement Multi-Stage GitLab DevSecOps Pipeline

Implement a multi-stage GitLab CI/CD pipeline integrating Continuous Integration and Continuous Delivery workflows.

**Continuous Integration**

| Stage | Function |
|---|---|
| Commit | Source code validation |
| Static Analysis | SAST, SCA, secret detection, IaC security |
| Build | Application and Docker image builds |
| Unit Test | Automated application testing |
| Container Scan | Container vulnerability assessment |
| Artifact Repository | Container image publishing |

**Continuous Delivery**

| Stage | Function |
|---|---|
| Configuration | Terraform validation and compliance mapping |
| Deployment | Release demonstration and manual approval |
| Dynamic Analysis | Conditional DAST security testing |
| Monitoring | Compliance evidence collection |

### Step 3: Implement Automated Security Scanning

Integrate shift-left security tools throughout the CI/CD pipeline.

Security controls:

- Semgrep for Static Application Security Testing (SAST).
- GitLab Secret Detection for exposed credentials.
- pip-audit for dependency vulnerability scanning.
- Dependency license compliance reporting.
- Trivy for Terraform IaC security scanning.
- Trivy for container image vulnerability scanning.
- Ruff for Python static code analysis.

### Step 4: Build and Test Application

Build and validate the FleetGov application using Python, FastAPI, Docker, and pytest.

Tasks:

- Install application dependencies.
- Validate Python application code.
- Build Docker container images.
- Execute automated unit tests.
- Generate JUnit XML testing reports.
- Preserve testing artifacts in GitLab.

### Step 5: Configure Artifact Repository

Configure GitLab Container Registry for container image storage and management.

Tasks:

- Build application container images.
- Perform container vulnerability assessments.
- Authenticate with GitLab Container Registry.
- Publish container images.
- Apply Git commit-based image tags.

### Step 6: Validate Terraform Infrastructure

Develop and validate modular AWS infrastructure using Terraform.

Infrastructure components:

- Virtual Private Cloud (VPC).
- Public and private subnets.
- Internet Gateway.
- Application Load Balancer.
- Security groups.
- IAM roles.
- Amazon ECS Fargate.
- Amazon CloudWatch logging resources.

Validation:

- Initialize Terraform without the remote backend.
- Validate Terraform configuration.
- Scan Terraform code for security misconfigurations.
- Review infrastructure security findings.

The demonstration pipeline validates Terraform code without provisioning live AWS infrastructure.

### Step 7: Configure Deployment Approval

Implement manual release authorization within GitLab CI/CD.

Tasks:

- Configure a manual approval job.
- Establish a controlled release workflow.
- Generate deployment demonstration evidence.
- Preserve pipeline execution records.

The release workflow demonstrates approval controls without performing a live production deployment.

### Step 8: Implement FedRAMP Compliance Evidence

Generate compliance-oriented evidence mapped to selected NIST SP 800-53 Rev. 5 security controls.

| Control | Security Activity |
|---|---|
| SA-11 | Developer security testing |
| RA-5 | Vulnerability scanning |
| CM-2 | Configuration baseline management |
| CM-3 | Configuration change control |
| SI-2 | Flaw remediation |
| CA-7 | Continuous monitoring |
| AU-6 | Audit record review and analysis |

Evidence:

- SAST security reports.
- Dependency vulnerability reports.
- Secret detection results.
- Terraform security scanning results.
- Container vulnerability reports.
- Unit testing reports.
- FedRAMP control mapping JSON.
- Compliance evidence collection JSON.
- CI/CD execution records.

### Step 9: Validate Pipeline Execution

Execute the GitLab CI/CD pipeline and verify automated job results.

Validation:

- Source validation.
- Static application security analysis.
- Dependency vulnerability scanning.
- Secret detection.
- Application build.
- Automated unit testing.
- Container security scanning.
- Container artifact publishing.
- Terraform infrastructure validation.
- Compliance evidence generation.

## Business Case

Organizations developing cloud applications for regulated environments require automated security testing, consistent infrastructure configuration, controlled software releases, and reliable compliance documentation. Implementing a multi-stage GitLab DevSecOps pipeline reduces manual processes, identifies vulnerabilities earlier in the software development lifecycle, strengthens application security, and improves engineering efficiency while supporting auditable software delivery practices.

## Project Outcome

- Implemented a multi-stage GitLab DevSecOps pipeline integrating GitHub source control, automated CI/CD workflows, and manual release approval.
- Automated application security testing using Semgrep, GitLab Secret Detection, pip-audit, and Trivy for vulnerability detection, dependency analysis, and container security.
- Integrated Python unit testing, Docker image builds, and GitLab Container Registry for automated application validation and artifact management.
- Implemented Terraform infrastructure validation and security scanning for AWS cloud resources, including VPC networking, Application Load Balancer, and ECS Fargate.
- Generated FedRAMP Moderate-aligned compliance evidence through NIST SP 800-53 control mapping, security reports, and CI/CD execution artifacts.

## Screenshots

### 1. Terraform Cloud Infrastructure

### 2. Application 

### 3. GitLab CI/CD Pipeline

### 4. Security Scanning Results

### 5. Compliance Evidence

### 6. Cloud Production Deployment

### 7. CI/CD Pipeline Successfully Completed

### 8. Runtime Security Monitoring
