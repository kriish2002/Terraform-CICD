# Azure Infrastructure Automation | Terraform CI/CD

![Terraform](https://img.shields.io/badge/Terraform-IaC-844FBA?logo=terraform&logoColor=white)
![Azure](https://img.shields.io/badge/Microsoft_Azure-Cloud-0078D4)
![Azure DevOps](https://img.shields.io/badge/Azure_DevOps-CI%2FCD-0078D7)
![Git](https://img.shields.io/badge/Git-Version_Control-F05032?logo=git&logoColor=white)

## Project overview

A modular Infrastructure as Code project for provisioning Azure resource groups, virtual networks and subnets using Terraform and an Azure DevOps YAML pipeline. Separate DEV and PROD configurations reuse shared modules.

## Architecture

```mermaid
flowchart TD
    A[Git repository] --> B[Azure DevOps pipeline]
    B --> C[Self-hosted agent]
    C --> D[Terraform environment: DEV or PROD]
    D --> E[Resource groups]
    E --> F[Virtual networks]
    F --> G[Subnets]
    D --> H[Azure Storage remote state]
```

## Repository structure

```text
Terraform-CICD/
├── azure-pipelines.yml
├── README.md
└── terraform/
    ├── environments/
    │   ├── dev/
    │   └── prod/
    └── modules/
        ├── resource-group/
        └── vnet/
```

## Engineering concepts

| Concept | Implementation |
| --- | --- |
| Modular IaC | Reusable resource group and networking modules |
| Dynamic provisioning | Map inputs and Terraform `for_each` |
| Dependency management | Explicit `depends_on` between resource group and VNet modules |
| Environment isolation | Separate DEV and PROD configurations and state keys |
| Remote state | Azure Storage backend configured by pipeline inputs |
| Authentication | Azure Resource Manager service connection with ID token generation enabled for plan and apply |

## CI/CD workflow

The [pipeline YAML](azure-pipelines.yml) defines the following sequential tasks in a single job:

```mermaid
flowchart LR
    A[Init] --> B[Validate]
    B --> C[Plan]
    C --> D[Publish plan artifact]
    D --> E[Download plan artifact]
    E --> F[Apply saved plan]
```

- **Init:** Initialize providers, modules and remote backend.
- **Validate:** Check Terraform configuration validity.
- **Plan:** Generate a saved execution plan (`tfplan`).
- **Publish / download:** Transfer the saved plan through pipeline artifacts.
- **Apply:** Execute the saved plan.

The pipeline defaults to DEV and supports selecting PROD. Both push and PR triggers are disabled; queue the Azure pipeline manually. Apply is opt-in through `applyChanges`, which defaults to false.

> **Deployment safety:** The YAML requires a manual run and explicit apply opt-in, but does not enforce a main-only branch restriction or an independent approval gate. Configure branch protection and appropriate approvals before applying to shared or production infrastructure. Saved plans may contain sensitive values; restrict artifact access.

## Getting started

1. Install Terraform 1.9 or newer (cross-variable validation requires 1.9) and configure authorized Azure access.
2. Prepare an Azure Storage backend and separate state keys for each environment.
3. Configure an Azure DevOps self-hosted agent, Terraform task extension, Azure Resource Manager service connection and pipeline variable group.
4. Review the environment-specific inputs and backend configuration.
5. Validate and review the plan before approving any deployment.

For local validation without initializing the remote backend:

```bash
cd terraform/environments/dev
terraform init -backend=false
terraform fmt -check -recursive
terraform validate
```

For an actual plan, initialize the configured backend and authenticate with Azure first. Review resource costs and permissions before applying.

## Security and operational practices

- Keep credentials, state files and saved plans out of Git.
- Use least-privilege Azure permissions and protect production deployment access.
- Review infrastructure changes through pull requests.
- Keep environment configuration and state separate.

## Author

[Krish — GitHub](https://github.com/kriish2002)
