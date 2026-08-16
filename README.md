<img width="1917" height="898" alt="Screenshot 2026-08-16 121808" src="https://github.com/user-attachments/assets/2cb67088-5f73-49ef-8ac0-46ecbb837622" />
# Terraform Multi-Environment Azure Infrastructure

Production-style Infrastructure as Code (IaC) project using **Terraform, Microsoft Azure, and Azure DevOps CI/CD**.

This project demonstrates how to provision and manage Azure infrastructure across **DEV, QA, and PROD environments** using reusable Terraform modules, remote state management, secure Azure authentication, and an automated CI/CD pipeline.

---

## Architecture

```text
                         Developer
                             |
                             v
                    +------------------+
                    |     GitHub       |
                    | Terraform Code   |
                    +--------+---------+
                             |
                             v
                    +------------------+
                    |   Azure DevOps   |
                    |     Pipeline     |
                    +--------+---------+
                             |
              +--------------+--------------+
              |              |              |
              v              v              v
          +-------+      +-------+      +-------+
          |  DEV  | ---> |  QA   | ---> | PROD  |
          +-------+      +-------+      +---+---+
                                           |
                                      Approval Gate
                                           |
                                           v
                                    Terraform Apply
                                           |
                                           v
                                  +----------------+
                                  |     Azure      |
                                  | Infrastructure |
                                  +----------------+

                     +-------------------------+
                     | Azure Storage Account    |
                     | Terraform Remote State  |
                     +-------------------------+

Project Overview

The goal of this project is to implement a reusable and controlled Terraform deployment model for multiple Azure environments.

The same Terraform module is reused across:

DEV
QA
PROD

Each environment maintains its own Terraform configuration and remote state.

The Azure DevOps pipeline follows this flow:

DEV Plan
   |
   v
QA Plan
   |
   v
PROD Plan
   |
   v
PROD Approval
   |
   v
PROD Apply

<img width="1917" height="897" alt="image" src="https://github.com/user-attachments/assets/e2e16756-efab-4847-bf48-96210693799d" />


Technologies Used

Technology	Purpose
Terraform	Infrastructure as Code
Microsoft Azure	Cloud infrastructure
Azure DevOps	CI/CD
Azure Repos	Source control / pipeline integration
GitHub	Project portfolio repository
Azure Storage Account	Terraform remote state
Azure Blob Storage	State file storage
Azure Service Connection	Azure authentication
WIF / OIDC	Secure passwordless authentication
PowerShell	Local administration

Repository Structure

terraform-multi-environment-azure/
│
├── .gitignore
├── README.md
├── azure-pipelines.yml
│
├── environments/
│   │
│   ├── dev/
│   │   ├── backend.tf
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── .terraform.lock.hcl
│   │
│   ├── qa/
│   │   ├── backend.tf
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── .terraform.lock.hcl
│   │
│   └── prod/
│       ├── backend.tf
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── .terraform.lock.hcl
│
└── modules/
    └── infrastructure/
        ├── main.tf
        ├── variables.tf
        └── outputs.tf

<img width="1917" height="930" alt="image" src="https://github.com/user-attachments/assets/2c75576a-7ded-4931-a008-e6730151099f" />


Terraform Module Design

A reusable Terraform module is used to avoid duplicating infrastructure code between environments.

modules/
└── infrastructure/
    ├── main.tf
    ├── variables.tf
    └── outputs.tf
Each environment calls the common infrastructure module.
For example:

DEV
 |
 +----> infrastructure module

QA
 |
 +----> infrastructure module

PROD
 |
 +----> infrastructure module

This provides consistency and makes infrastructure easier to maintain.


Environment Strategy

The project uses three separate environments:

DEV

Used for development and initial Terraform validation.

Pipeline performs:

Terraform Init
       |
Terraform Validate
       |
Terraform Plan

QA

QA runs after DEV completes successfully.

Pipeline performs:

Terraform Init
       |
Terraform Validate
       |
Terraform Plan

QA depends on DEV:
dependsOn: DEV

PROD

PROD runs after QA completes successfully.

The PROD stage performs:

Terraform Init
       |
Terraform Validate
       |
Terraform Plan
       |
Approval
       |
Terraform Apply

The production deployment uses an Azure DevOps Environment named:
prod
This provides a controlled approval gate before production infrastructure is changed.

Terraform Remote State

Terraform state is stored remotely in Azure Blob Storage.

Example structure:

Azure Storage Account
        |
        +---- tfstate
              |
              +---- dev/terraform.tfstate
              |
              +---- qa/terraform.tfstate
              |
              +---- prod/terraform.tfstate
<img width="1641" height="660" alt="image" src="https://github.com/user-attachments/assets/44bf056b-9b90-463e-a496-6aa06c03bb76" />


Separate state files are maintained for each environment.

This prevents DEV, QA, and PROD state from being mixed together.

Remote state also provides centralized state management for the CI/CD pipeline.

State Locking

During Terraform operations, the pipeline acquires a state lock:
Acquiring state lock...
After the Terraform operation:
Releasing state lock...
This helps prevent multiple Terraform operations from modifying the same state simultaneously.

Authentication

The Azure DevOps pipeline uses an Azure service connection:
sc-terraform-azure

The project uses Workload Identity Federation (WIF/OIDC) instead of storing a client secret in the pipeline.

<img width="1917" height="907" alt="image" src="https://github.com/user-attachments/assets/8411e865-ad19-4cfc-b608-1357517b1cce" />


Terraform receives the authentication information through environment variables:

ARM_CLIENT_ID
ARM_TENANT_ID
ARM_SUBSCRIPTION_ID
ARM_USE_OIDC
ARM_OIDC_TOKEN

This avoids storing long-lived Azure credentials in the repository.

CI/CD Pipeline

The pipeline is defined in:
azure-pipelines.yml

Pipeline flow:

                  Git Push
                     |
                     v
              Azure DevOps
                     |
                     v
                  DEV
             Init/Validate/Plan
                     |
                     v
                   QA
             Init/Validate/Plan
                     |
                     v
                  PROD
             Init/Validate/Plan
                     |
                     v
              Approval Gate
                     |
                     v
              Terraform Apply

DEV Pipeline

The DEV stage:

Checks out the repository.
Installs Terraform.
Authenticates with Azure.
Initializes Terraform.
Validates Terraform configuration.
Generates a Terraform plan.

Commands used:

terraform init
terraform validate
terraform plan

QA Pipeline

QA executes after DEV:
dependsOn: DEV

It performs:

terraform init
terraform validate
terraform plan

This ensures that the QA configuration is valid before moving toward production.

PROD Pipeline

PROD executes after QA:
dependsOn: QA

The PROD pipeline performs:

terraform init
terraform validate
terraform plan

After the plan stage, the production deployment requires approval.

Once approved:
terraform apply -auto-approve
is executed.

Production Approval

Production deployment uses an Azure DevOps Environment:
prod

The deployment job is associated with this environment.

This allows an approval/check to be configured before Terraform modifies production infrastructure.

Conceptually:

QA Success
    |
    v
PROD Plan
    |
    v
Approval Required
    |
    +---- Reject --> Deployment stops
    |
    +---- Approve --> Terraform Apply

Infrastructure Verification

Terraform can verify whether the real Azure infrastructure matches the Terraform configuration.

Example:
No changes. Your infrastructure matches the configuration.

This means Terraform detected no drift between the configuration and the current infrastructure/state.

The PROD deployment in this project successfully produced:
Apply complete! Resources: 0 added, 0 changed, 0 destroyed.
and returned the production resource group outputs.


Terraform Workflow

The overall workflow is:

Write Terraform
      |
      v
terraform fmt
      |
      v
terraform init
      |
      v
terraform validate
      |
      v
terraform plan
      |
      v
Code Commit
      |
      v
Azure DevOps Pipeline
      |
      v
DEV → QA → PROD
      |
      v
Production Approval
      |
      v
terraform apply

<img width="1641" height="616" alt="image" src="https://github.com/user-attachments/assets/59ad7814-c91e-46d6-8c00-be20c4f401c4" />


Key DevOps Concepts Demonstrated

This project demonstrates practical knowledge of:

Infrastructure as Code
Terraform modules
Terraform remote state
Environment separation
Terraform state locking
Terraform plan and apply
Infrastructure drift detection
Azure DevOps YAML pipelines
CI/CD
Pipeline stage dependencies
Production approval gates
Azure service connections
Workload Identity Federation
OIDC authentication
Azure Blob Storage
Git branching and repositories
Infrastructure deployment automation

Security Practices

The repository intentionally excludes:
.terraform/
*.tfstate
*.tfstate.*
*.tfvars

Generated Terraform provider binaries are also not committed to Git.

Terraform provider versions are controlled through:
.terraform.lock.hcl
No Azure client secrets or passwords are stored in the repository.

Benefits of This Architecture
Reusability

The same Terraform module can be used across multiple environments.

Consistency

DEV, QA, and PROD use the same infrastructure definition.

Separation

Each environment has its own Terraform state.

Security

Azure authentication uses WIF/OIDC instead of long-lived secrets.

Automation

Infrastructure deployment is integrated into Azure DevOps CI/CD.

Production Control

PROD changes require an approval before Terraform Apply.

Maintainability

Infrastructure code is separated into reusable modules.


Future Improvements

Possible enhancements include:

Terraform plan artifact promotion between stages
Separate Azure subscriptions for DEV/QA/PROD
Azure Key Vault integration
SonarQube / security scanning
Checkov or tfsec scanning
Terraform test automation
Azure Monitor integration
Infrastructure drift detection
Pull Request validation
Branch policies
Remote state storage with additional security controls
Automated rollback strategy

Project Outcome

The project provides an end-to-end example of managing Azure infrastructure using Terraform and Azure DevOps.

The final deployment model is:

GitHub
   |
   v
Azure DevOps
   |
   v
Terraform
   |
   +---- DEV
   |
   +---- QA
   |
   +---- PROD
           |
           v
       Approval
           |
           v
        Azure

Author

Swapnil Shende

Azure DevOps Engineer


Skills demonstrated:

Azure Terraform Azure DevOps CI/CD Infrastructure as Code Git OIDC WIF























