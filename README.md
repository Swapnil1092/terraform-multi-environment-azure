# ☁️ Terraform Multi-Environment Azure Infrastructure

<p align="center">
  <b>Terraform • Microsoft Azure • Azure DevOps • YAML CI/CD • Remote State • Workload Identity Federation</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Infrastructure-Terraform-844FBA?logo=terraform&logoColor=white" alt="Terraform">
  <img src="https://img.shields.io/badge/Cloud-Microsoft%20Azure-0078D4?logo=microsoftazure&logoColor=white" alt="Azure">
  <img src="https://img.shields.io/badge/CI%2FCD-Azure%20DevOps-0078D7?logo=azuredevops&logoColor=white" alt="Azure DevOps">
  <img src="https://img.shields.io/badge/Authentication-WIF-5C2D91?logo=microsoft&logoColor=white" alt="Workload Identity Federation">
</p>

---

## 📌 Project Overview

This project demonstrates a **multi-environment Infrastructure as Code (IaC) setup on Microsoft Azure using Terraform**, integrated with an **Azure DevOps YAML pipeline**.

The same reusable Terraform module is used across:

- 🟢 **DEV**
- 🟡 **QA**
- 🔴 **PROD**

Each environment has its own Terraform configuration and remote state location, while the common infrastructure logic is maintained in a reusable module.

The deployment flow is controlled through Azure DevOps:

```text
Code Commit
    │
    ▼
Azure DevOps Pipeline
    │
    ▼
┌──────────────┐
│ DEV          │
│ Init         │
│ Validate     │
│ Plan         │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│ QA           │
│ Init         │
│ Validate     │
│ Plan         │
└──────┬───────┘
       │
       ▼
┌──────────────────────────────┐
│ PROD                         │
│ Init → Validate → Plan       │
└──────────────┬───────────────┘
               │
               ▼
       🔐 Environment Approval
               │
               ▼
┌──────────────────────────────┐
│ PROD APPLY                   │
│ terraform apply -auto-approve│
└──────────────┬───────────────┘
               │
               ▼
        ☁️ Microsoft Azure
```

---

## 🏗️ Architecture

### High-Level Architecture

```mermaid
flowchart LR
    A[👨‍💻 Developer<br/>Git Commit] --> B[📦 Azure DevOps Repo]
    B --> C[⚙️ Azure DevOps YAML Pipeline]

    C --> D[🟢 DEV<br/>Terraform Init<br/>Validate + Plan]
    D --> E[🟡 QA<br/>Terraform Init<br/>Validate + Plan]
    E --> F[🔴 PROD<br/>Terraform Init<br/>Validate + Plan]

    F --> G{🔐 PROD Environment<br/>Approval}
    G -->|Approved| H[🚀 Terraform Apply]
    G -->|Rejected| X[⛔ Deployment Stopped]

    H --> I[☁️ Azure Subscription]
    I --> J[🟢 rg-terraform-dev]
    I --> K[🟡 rg-terraform-qa]
    I --> L[🔴 rg-terraform-prod]

    H -.-> M[(🗄️ Azure Storage<br/>Remote Terraform State)]
```

### Terraform Design

```mermaid
flowchart TD
    A[Environment Configuration] --> B[environments/dev]
    A --> C[environments/qa]
    A --> D[environments/prod]

    B --> E[Reusable Infrastructure Module]
    C --> E
    D --> E

    E --> F[Azure Resource Group]

    B --> G[(DEV Remote State)]
    C --> H[(QA Remote State)]
    D --> I[(PROD Remote State)]
```

### CI/CD Flow

```mermaid
sequenceDiagram
    participant Dev as Developer
    participant Repo as Azure DevOps Repo
    participant Pipe as Azure Pipeline
    participant TF as Terraform
    participant Azure as Azure
    participant Approval as PROD Approval

    Dev->>Repo: Commit / Push
    Repo->>Pipe: Pipeline Trigger
    Pipe->>TF: DEV Init + Validate + Plan
    TF->>Azure: Read infrastructure/state
    Pipe->>TF: QA Init + Validate + Plan
    TF->>Azure: Read infrastructure/state
    Pipe->>TF: PROD Init + Validate + Plan
    TF->>Azure: Read infrastructure/state
    Pipe->>Approval: Request PROD approval
    Approval-->>Pipe: Approved
    Pipe->>TF: terraform apply
    TF->>Azure: Create / Update infrastructure
    Azure-->>TF: Deployment result
```

---

## 🧩 Technology Stack

| Area | Technology |
|---|---|
| ☁️ Cloud | Microsoft Azure |
| 🏗️ IaC | Terraform |
| 🔄 CI/CD | Azure DevOps Pipelines |
| 📝 Pipeline | YAML |
| 🔐 Azure Authentication | Workload Identity Federation |
| 🗄️ Terraform State | Azure Storage Account / Blob |
| 📦 Terraform Design | Reusable Module |
| 💻 Agent | `ubuntu-latest` |
| 🌍 Environments | DEV / QA / PROD |

---

## 📁 Repository Structure

```text
terraform-multi-environment-azure/
│
├── 📄 README.md
├── 📄 azure-pipelines.yml
├── 📄 .gitignore
│
├── 📂 environments/
│   │
│   ├── 📂 dev/
│   │   ├── backend.tf
│   │   ├── main.tf
│   │   ├── outputs.tf
│   │   ├── variables.tf
│   │   ├── terraform.tfvars
│   │   └── .terraform.lock.hcl
│   │
│   ├── 📂 qa/
│   │   ├── backend.tf
│   │   ├── main.tf
│   │   ├── outputs.tf
│   │   ├── variables.tf
│   │   ├── terraform.tfvars
│   │   └── .terraform.lock.hcl
│   │
│   └── 📂 prod/
│       ├── backend.tf
│       ├── main.tf
│       ├── outputs.tf
│       ├── variables.tf
│       ├── terraform.tfvars
│       └── .terraform.lock.hcl
│
├── 📂 modules/
│   └── 📂 infrastructure/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
└── 📂 docs/
    └── 📂 screenshots/
        ├── 01-azure-resource-groups.png
        ├── 02-azure-devops-service-connection.png
        ├── 03-terraform-remote-state.png
        ├── 04-azure-devops-repository.png
        └── 05-pipeline-success-and-approval.png
```

---

# 🔧 How the Terraform Configuration Works

## 1️⃣ Environment-specific configuration

Each environment has its own configuration:

```text
environments/
├── dev/
├── qa/
└── prod/
```

For example, the environment variables define the resource group and Azure region:

```hcl
resource_group_name = "rg-terraform-dev"
location            = "Central India"
```

QA and PROD use their respective resource group names.

---

## 2️⃣ Reusable Terraform Module

The common infrastructure logic is maintained under:

```text
modules/infrastructure/
├── main.tf
├── variables.tf
└── outputs.tf
```

The environment folders consume this reusable module instead of duplicating the infrastructure code.

Conceptually:

```text
DEV  ─────┐
QA   ─────┼──► modules/infrastructure ───► Azure
PROD ─────┘
```

This makes the project easier to maintain and keeps environment configuration separate from reusable infrastructure logic.

---

# 🗄️ Terraform Remote State

Terraform state is stored remotely in an **Azure Storage Account** instead of relying only on a local state file.

The configured state storage is organized by environment, with the project using a `tfstate` container and environment-specific state paths.

Example:

```text
Azure Storage Account
        │
        └── tfstate
             ├── dev/
             │    └── terraform.tfstate
             │
             ├── qa/
             │    └── terraform.tfstate
             │
             └── prod/
                  └── terraform.tfstate
```

### Why remote state?

- 🔐 Centralized state
- 👥 Shared access for team members and pipelines
- 🔒 Terraform state locking support
- 🔄 Consistent state between local and CI/CD execution
- ☁️ State remains available independently of the build agent

> ⚠️ Terraform state files are intentionally excluded from GitHub. The repository contains Terraform configuration and lock files, while the actual state is maintained remotely in Azure Storage.

---

# 🔐 Azure Authentication

The Azure DevOps project uses an Azure Resource Manager service connection:

```text
sc-terraform-azure
```

Authentication is configured using:

```text
Workload Identity Federation (WIF)
```

The pipeline receives temporary identity information from the Azure DevOps service connection and exports the required Terraform Azure authentication variables.

```text
Azure DevOps Pipeline
        │
        ▼
Service Connection
sc-terraform-azure
        │
        ▼
Workload Identity Federation
        │
        ▼
Microsoft Entra ID
        │
        ▼
Azure Subscription
        │
        ▼
Terraform
```

This avoids storing a long-lived Azure client secret directly inside the YAML pipeline.

---

# ⚙️ Azure DevOps Pipeline

The pipeline is defined in:

```text
azure-pipelines.yml
```

It is triggered from the `master` branch.

### Pipeline stages

```text
🟢 DEV
  │
  ├── Install Terraform
  ├── Azure Authentication
  ├── terraform init
  ├── terraform validate
  └── terraform plan
       │
       ▼
🟡 QA
  │
  ├── Install Terraform
  ├── Azure Authentication
  ├── terraform init
  ├── terraform validate
  └── terraform plan
       │
       ▼
🔴 PROD
  │
  ├── Install Terraform
  ├── Azure Authentication
  ├── terraform init
  ├── terraform validate
  └── terraform plan
       │
       ▼
🔐 PROD Approval
       │
       ▼
🚀 PROD Apply
  ├── terraform init
  └── terraform apply -auto-approve
```

---

# 🔍 Terraform Commands Used

### Initialize

```bash
terraform init
```

Initializes Terraform and configures the backend/providers.

### Validate

```bash
terraform validate
```

Checks whether the Terraform configuration is syntactically and structurally valid.

### Plan

```bash
terraform plan
```

Shows what Terraform intends to create, modify, or destroy.

### Apply

```bash
terraform apply -auto-approve
```

Applies the approved Terraform configuration to Azure.

---

# 🔐 PROD Approval Gate

Production deployment is connected to the Azure DevOps environment:

```text
prod
```

The environment contains an approval/check before the production apply job.

```text
PROD PLAN
    │
    ▼
┌─────────────────────┐
│ 🔐 PROD APPROVAL    │
│                     │
│ All approvers must  │
│ approve             │
└──────────┬──────────┘
           │
     ┌─────┴─────┐
     │           │
  Approved     Rejected
     │           │
     ▼           ▼
PROD APPLY     STOP
```

This provides a manual control point before infrastructure changes are applied to production.

---

# 📸 Project Evidence

## ☁️ Azure Resource Groups

The Azure portal shows the environment resource groups created for the project:

- `rg-terraform-dev`
- `rg-terraform-qa`
- `rg-terraform-prod`
- `rg-terraform-state`

![Azure Resource Groups](docs/screenshots/01-azure-resource-groups.png)

---

## 🔐 Azure DevOps Service Connection

The Azure DevOps project uses the service connection:

```text
sc-terraform-azure
```

Authentication method:

```text
Workload Identity Federation (Manual)
```

![Azure DevOps Service Connection](docs/screenshots/02-azure-devops-service-connection.png)

---

## 🗄️ Remote Terraform State

Terraform state is visible inside the Azure Storage Account under the `tfstate` container.

The screenshot shows the environment-specific state path and `terraform.tfstate`.

![Terraform Remote State](docs/screenshots/03-terraform-remote-state.png)

---

## 📂 Azure DevOps Repository

The Azure DevOps repository contains:

```text
environments/
modules/
azure-pipelines.yml
```

The repository separates reusable Terraform modules from environment-specific configuration.

![Azure DevOps Repository](docs/screenshots/04-azure-devops-repository.png)

---

## ✅ Successful Pipeline & PROD Approval

The Azure DevOps pipeline shows successful execution through:

```text
Terraform DEV
      ↓
Terraform QA
      ↓
Terraform PROD
```

The PROD stage contains the production deployment job and approval check.

![Pipeline Success and Approval](docs/screenshots/05-pipeline-success-and-approval.png)

---

# 📊 Environment Comparison

| Environment | Terraform Plan | Apply | Approval |
|---|---:|---:|---:|
| 🟢 DEV | ✅ | — | — |
| 🟡 QA | ✅ | — | — |
| 🔴 PROD | ✅ | ✅ | 🔐 Required |

This pipeline intentionally uses **Plan** for DEV and QA, while PROD proceeds to **Apply only after the configured environment approval**.

---

# 🔄 End-to-End Execution

```text
                 ┌─────────────────────┐
                 │ 👨‍💻 Code Change     │
                 └──────────┬──────────┘
                            │
                            ▼
                 ┌─────────────────────┐
                 │ 📦 Git Repository   │
                 └──────────┬──────────┘
                            │
                            ▼
                 ┌─────────────────────┐
                 │ ⚙️ Azure Pipeline   │
                 └──────────┬──────────┘
                            │
             ┌──────────────┼──────────────┐
             ▼              ▼              ▼
          🟢 DEV          🟡 QA          🔴 PROD
          Init            Init            Init
          Validate        Validate        Validate
          Plan            Plan            Plan
             │              │              │
             └──────────────┴──────────────┘
                                           │
                                           ▼
                                ┌────────────────────┐
                                │ 🔐 PROD Approval   │
                                └─────────┬──────────┘
                                          │
                                          ▼
                                ┌────────────────────┐
                                │ 🚀 Terraform Apply │
                                └─────────┬──────────┘
                                          │
                                          ▼
                                ┌────────────────────┐
                                │ ☁️ Microsoft Azure │
                                └────────────────────┘
```

---

# 🎯 Key Implementation Points

### Infrastructure as Code
Terraform is used to define Azure infrastructure declaratively.

### Reusable Modules
Common infrastructure logic is centralized in:

```text
modules/infrastructure
```

### Environment Isolation
DEV, QA and PROD have separate Terraform working directories and backend configuration.

### Remote State
Terraform state is maintained in Azure Storage rather than committed to source control.

### CI/CD
Azure DevOps YAML automates Terraform initialization, validation, planning and production application.

### Secure Authentication
The Azure DevOps service connection uses Workload Identity Federation rather than embedding a long-lived client secret in the pipeline.

### Production Control
A dedicated Azure DevOps `prod` environment provides an approval gate before the production apply job.

---

# 🧹 Git & Security Practices

The repository intentionally excludes generated Terraform files such as:

```text
.terraform/
*.tfstate
*.tfstate.backup
```

The `.terraform.lock.hcl` files are retained to keep Terraform provider dependency selections consistent.

No Azure credentials, client secrets, access keys or Terraform state files should be committed to the repository.

---

# 🚀 Running the Project Locally

Select an environment:

```powershell
cd environments/dev
```

Initialize:

```powershell
terraform init
```

Validate:

```powershell
terraform validate
```

Review changes:

```powershell
terraform plan
```

Apply when appropriate:

```powershell
terraform apply
```

The same pattern can be used for:

```text
environments/qa
environments/prod
```

> Production changes should normally be controlled through the Azure DevOps pipeline and its configured approval process.

---

# 🧭 Project Flow at a Glance

```text
Terraform Code
      │
      ├── Environment Configuration
      │       ├── DEV
      │       ├── QA
      │       └── PROD
      │
      └── Reusable Module
              │
              ▼
       Azure Infrastructure
              │
              └── Remote Terraform State

Git Push
   │
   ▼
Azure DevOps Pipeline
   │
   ├── DEV Plan
   ├── QA Plan
   ├── PROD Plan
   ├── PROD Approval
   └── PROD Apply
```

---

## 📝 Notes

This repository represents a hands-on implementation of **Terraform-based Azure infrastructure with environment separation and Azure DevOps CI/CD controls**.

The screenshots in this README provide visual evidence of the Azure resources, remote state, Azure DevOps repository, service connection and successful pipeline execution.

---

## 👤 Project

**Terraform Multi-Environment Azure Infrastructure**

Built with:

`Terraform` • `Azure` • `Azure DevOps` • `YAML` • `Workload Identity Federation` • `Remote Terraform State`
