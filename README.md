# NextOps Frontend Deployment (Azure Pipelines YAML + Terraform)

End-to-end Infrastructure as Code (Terraform) and CI/CD deployment pipeline (Azure Pipelines YAML) for the **NextOps Industrial Dashboard** React/Vite frontend on Microsoft Azure.

## Project Summary

I built a CI/CD pipeline in Azure DevOps using YAML to deploy a React application on an Azure Linux VM. I used a self-hosted Windows agent, and the pipeline has three stages.

In the first stage, Terraform creates the infrastructure, with the state file stored in Azure Storage. Then an SSH task installs Nginx on the VM.

In the second stage, I install Node.js, run npm install and npm run build, and publish the dist folder as a pipeline artifact.

In the third stage, I download the artifact and copy it to `/var/www/html` over SSH. Nginx serves the application.

## Overview

This repository combines three components to provision Azure infrastructure, build the frontend application, and deploy it to an Azure Ubuntu VM running Nginx:

1. **Azure Pipelines YAML (`azure-pipelines.yml`)** — A three-stage CI/CD pipeline using a self-hosted agent (`New Self Hosted Agent`) to provision infrastructure, build the React app, and deploy static assets over SSH.
2. **Terraform Infrastructure (`Child_module/`, `environment/`)** — Modular Terraform configurations for Azure Resource Groups, Virtual Networks, Subnets, Public IPs, Network Security Groups, and Linux Virtual Machines across `Dev`, `QA`, and `Prod` environments.
3. **Frontend Dashboard (`nextops-dashboard_code/`)** — The NextOps Industrial Thermal Power Generation Intelligence dashboard built with React 19, TypeScript, Vite 8, Tailwind CSS 4, Three.js / React Three Fiber, Recharts, and Leaflet.

---

## Repository Structure

```text
.
├── azure-pipelines.yml          # Multi-stage Azure DevOps CI/CD pipeline
├── README.md                    # Project documentation
├── Child_module/                # Reusable Terraform child modules
│   ├── azure_resource_Group/    # Azure Resource Group
│   ├── azure_virtual_network/   # Virtual Network (VNet)
│   ├── azure_subnet/            # Subnet (outputs subnet_ids)
│   ├── azure_public_ip/         # Static Standard Public IP (outputs public_ip_ids)
│   └── azure_virtual_machine/   # NSG (SSH/22, HTTP/80), NIC, Ubuntu Linux VM
├── environment/                 # Environment-specific Terraform root modules
│   ├── Nextops_Dev/             # Active Dev environment configuration
│   ├── Nextops_qa/              # QA environment template (tfvars commented out)
│   └── Nextops_prod/            # Prod environment template (tfvars commented out)
└── nextops-dashboard_code/      # React + TypeScript + Vite frontend app
    ├── src/
    │   ├── components/          # UI widgets, schematics, 3D digital twin, copilot
    │   ├── components/pages/    # Route pages (Dashboard, Fleet, Alarms, Trends, etc.)
    │   ├── config/api.ts        # Backend API & Copilot endpoint configuration
    │   ├── types/               # TypeScript definitions
    │   └── utils/               # Helper utilities
    ├── public/                  # Static assets and logos
    ├── Dockerfile               # Multi-stage Node 20 -> Nginx Alpine build
    ├── nginx.conf               # SPA routing configuration for Nginx
    ├── package.json             # Dependencies and npm scripts
    └── README.md                # Manual Azure VM deployment guide
```

---

## CI/CD Pipeline (`azure-pipelines.yml`)

The pipeline runs on the **`New Self Hosted Agent`** pool and contains three stages:

### Stage 1: `terraform` — Provision Infrastructure & Prepare VM
Runs in `environment/Nextops_Dev` using the `azurerm` Terraform provider (`= 5.16.0`):
- **`terraform init`**: Initializes remote Azure Storage backend (`rg-test1` / `rgtest122` / container `new-cont` / key `cont.tfstate`) via service connection `Awaniahcom`.
- **`terraform validate`**: Validates Terraform configuration.
- **`terraform plan` & `terraform show`**: Generates and prints the execution plan.
- **`terraform apply -auto-approve`**: Provisions the resource group, VNet, subnet, public IP, NSG (allowing TCP ports `22` and `80`), NIC, and Ubuntu 24.04 LTS VM.
- **`SSH@0` (`nextop-dev-2012`)**: Installs Nginx and prepares `/var/www/html` ownership on the target VM.

### Stage 2: `builtstage` — Build & Publish Frontend
- Installs **Node.js 20.x**.
- Runs `npm install` and `npm run build` in `nextops-dashboard_code/`.
- Publishes `nextops-dashboard_code/dist` as the pipeline artifact **`nextops-dashboard_code_dist`**.

### Stage 3: `deploystage` — Deploy to Dev VM
Depends on `builtstage` and targets the **`Dev`** environment:
- Downloads the built artifact using `DownloadPipelineArtifact@2`.
- Uses `CopyFilesOverSSH@0` (`nextop-dev-2012`) to copy `dist/**` to `/var/www/html` with `cleanTargetFolder: true`.

---

## Azure DevOps Prerequisites

Before running `azure-pipelines.yml`, configure the following in Azure DevOps:

| Item | Name in YAML | Purpose |
| --- | --- | --- |
| Agent Pool | `New Self Hosted Agent` | Runs Terraform, Node.js build, and SSH deploy jobs |
| ARM Service Connection | `Awaniahcom` | Authenticates Terraform backend and Azure resource provisioning |
| SSH Service Connection | `nextop-dev-2012` | Connects to the provisioned Ubuntu VM for Nginx setup and deployment |
| Environment | `Dev` | Target deployment environment for the `deploystage` job |

---

## Terraform Usage (Local)

Each environment folder under `environment/` consumes the reusable modules from `Child_module/`.

```bash
cd environment/Nextops_Dev
terraform init
terraform validate
terraform plan
terraform apply
```

- `Nextops_Dev/terraform.tfvars` contains active configuration values (update region, CIDRs, `ssh_allowed_cidr`, and credentials before applying).
- `Nextops_qa/terraform.tfvars` and `Nextops_prod/terraform.tfvars` are commented-out templates ready to be customized.

> **Security note:** Replace any hardcoded `admin_password` values with Azure DevOps secret variables, Azure Key Vault, or SSH keys before using in shared or production environments.

---

## Frontend Development (`nextops-dashboard_code/`)

### Tech Stack
- **Framework:** React 19, TypeScript 6, Vite 8
- **Styling:** Tailwind CSS 4, Lucide icons
- **Visualization & 3D:** Recharts, Leaflet / React Leaflet, Three.js / React Three Fiber
- **Utilities:** React Router 7, date-fns, react-markdown, html2canvas, jsPDF

### Environment Variables
API endpoints are configured in `nextops-dashboard_code/src/config/api.ts`:

```env
VITE_API_BASE_URL=https://api.nextops.live
VITE_COPILOT_API_BASE_URL=https://ai.nextops.live
```

Override these using a `.env` file inside `nextops-dashboard_code/` for local or custom backend deployments.

### Run Locally

```bash
cd nextops-dashboard_code
npm install
npm run dev      # Start Vite dev server
npm run lint     # Run ESLint
npm run build    # Type-check (tsc -b) and build production assets to dist/
npm run preview  # Preview production build locally
```

### Run with Docker

```bash
cd nextops-dashboard_code
docker build -t nextops-dashboard .
docker run -p 80:80 nextops-dashboard
```

The multi-stage `Dockerfile` compiles the app using `node:20-alpine` and serves the static bundle through `nginx:alpine` using `nginx.conf` for SPA routing.

For manual VM deployment instructions without a pipeline, see [nextops-dashboard_code/README.md](nextops-dashboard_code/README.md).

---

## Challenges & Resolutions

First, the SSH connection was timing out. I found that the NSG rule allowed only a placeholder IP, so I updated it with my public IP through Terraform.

Second, the website showed 403 Forbidden. I checked the Nginx error log and found that the files were inside an extra subfolder, so `index.html` was not in the web root. I moved the files and corrected the source path.
