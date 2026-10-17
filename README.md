FleetGov | FedRAMP DevSecOps CI/CD Pipeline

￼ ￼ ￼ ￼ ￼ ￼

Project Overview

FleetGov is a FedRAMP Moderate-aligned DevSecOps portfolio project demonstrating secure application development, automated CI/CD pipelines, Infrastructure as Code (IaC), container security, and compliance evidence generation.

The project uses GitHub for source control and GitLab CI/CD for automated security validation, testing, container builds, and compliance documentation.

Project Type: Cloud Engineering | DevSecOps | Infrastructure as Code | Security Automation

Business Objective

Demonstrate an automated software delivery workflow for a government-oriented fleet management application while incorporating security checks, change management, and NIST SP 800-53 Rev. 5 control mapping.

Technology Stack

CategoryTechnologiesCloud PlatformAWSInfrastructure as CodeTerraformSource ControlGitHub, GitCI/CDGitLab CI/CDApplicationPython 3.12, FastAPIContainerizationDockerStatic AnalysisSemgrep, RuffDependency Securitypip-auditSecret DetectionGitLab Secret DetectionIaC SecurityTrivyContainer SecurityTrivyUnit Testingpytest, pytest-covDynamic SecurityGitLab DAST (conditional)ComplianceFedRAMP Moderate, NIST SP 800-53 Rev. 5 

AWS Infrastructure Architecture

The Terraform configuration defines an AWS architecture using:

Virtual Private Cloud (VPC)

Public and private subnets

Application Load Balancer (ALB)

Amazon ECS Fargate

Security groups and IAM roles

Amazon CloudWatch logging resources

Architecture Flow

Internet | Internet Gateway | Application Load Balancer (Public Subnets) | Target Group | ECS Fargate Tasks (Private Subnets) | FleetGov Application 

The Terraform infrastructure is maintained as code and validated in CI/CD. The current demonstration pipeline does not provision AWS resources.

GitLab DevSecOps CI/CD Pipeline

Continuous Integration (CI)

StagePurpose1. CommitRepository and source validation2. Static AnalysisSAST, dependency audit, secret detection, IaC scanning3. BuildPython application and Docker image builds4. Unit TestApplication functionality and coverage testing5. Container ScanContainer vulnerability assessment6. Artifact RepositoryPublish container images to GitLab Container Registry 

Continuous Delivery (CD)

StagePurpose1. ConfigurationTerraform validation and FedRAMP control mapping2. DeploymentRelease demonstration and manual approval3. Dynamic AnalysisDAST when a reachable application URL is configured4. MonitoringCompliance evidence generation 

Shift-Left Security

The pipeline integrates security testing early in the software development lifecycle.

SAST: Semgrep

Software Composition Analysis: pip-audit

Secret Detection: GitLab Secret Detection

Infrastructure Security: Trivy Terraform scanning

Container Security: Trivy image scanning

Code Quality: Ruff

Dynamic Application Security: DAST when configured

High- and critical-severity findings can block applicable security jobs.

Terraform Validation

Terraform validation checks infrastructure configuration without requiring active AWS infrastructure.

cd terraform/environments/dev terraform init -backend=false -input=false terraform validate 

Terraform security scanning:

trivy config terraform/environments/dev \ --severity HIGH,CRITICAL \ --exit-code 1 

FedRAMP Compliance Evidence

FleetGov includes automated evidence generation aligned with selected NIST SP 800-53 Rev. 5 controls.

ControlSecurity ActivitySA-11Developer security testingRA-5Vulnerability monitoring and scanningCM-2Configuration baselinesCM-3Configuration change controlSI-2Flaw remediationCA-7Continuous monitoringAU-6Audit record review and analysis 

Generated Evidence

FedRAMP Control Mapping

compliance/control-mapping.json 

FedRAMP Evidence Collection

compliance/fedramp-evidence.json 

These files are generated as GitLab job artifacts. They document control mappings and pipeline activities, but do not establish FedRAMP authorization or independently verify control effectiveness.

Manual Approval Gate

The GitLab pipeline includes a manual production approval job to demonstrate controlled release authorization.

The current approval job is informational and does not trigger an actual production deployment.

Monitoring and Observability

The project demonstrates pipeline execution monitoring, job logs, security reports, and automated compliance evidence collection.

Live application monitoring and cloud runtime telemetry require separately configured infrastructure and integrations.

Project Screenshots

The following screenshots document the project's engineering workflow.

1. Terraform Cloud Infrastructure

2. GitHub Actions Successful Workflow

3. GitLab CI/CD Pipeline

4. Security Scanning Results

5. Compliance Evidence

6. Cloud Production Deployment

7. CI/CD Pipeline Successfully Completed

8. Runtime Security Monitoring

9. Application

Screenshots should be included only where the corresponding implementation or demonstration has been completed. Simulated activities must be labeled accordingly.

Project Outcomes

Implemented a ten-stage GitLab DevSecOps pipeline.

Automated application security and dependency scanning.

Integrated Terraform infrastructure validation.

Implemented container vulnerability scanning.

Published container artifacts to GitLab Container Registry.

Generated FedRAMP-oriented compliance evidence.

Demonstrated release approval and pipeline execution workflows.

Validated application functionality through automated testing.

Disclaimer

FleetGov is an engineering portfolio demonstration aligned with selected FedRAMP Moderate security practices. It is not a FedRAMP-authorized system and does not represent a completed FedRAMP assessment.


