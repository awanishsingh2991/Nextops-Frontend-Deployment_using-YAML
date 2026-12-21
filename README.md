# NextOps Frontend Deployment

Infrastructure and CI/CD configuration for building the NextOps Industrial Dashboard and deploying its static frontend to an Azure Linux VM running Nginx.

The repository contains:

- An Azure Pipelines definition (`azure-pipelines.yml`) for Terraform provisioning, frontend build, and SSH-based deployment.
- Terraform root configurations for Dev, QA, and Prod, plus reusable Azure infrastructure modules.
- A React, TypeScript, and Vite frontend in `nextops-dashboard_code/`.

> **Scope:** The checked-in pipeline targets the Dev environment only. Review the pipeline caveats below before relying on it for automated deployments.

## Deployment flow

```text
Azure Pipelines (self-hosted Windows agent)
  ├─ Terraform: initialize state, validate/plan/apply Dev infrastructure
  ├─ Build: install Node.js 20, install frontend dependencies, build dist/
  └─ Deploy: transfer build files over SSH to /var/www/html
                                  └─ Nginx serves the frontend
```

The pipeline uses Azure DevOps service connections for Azure authentication and SSH access. The frontend build is a static bundle; its API services are configured separately through Vite environment variables.

## Repository layout

```text
.
├── azure-pipelines.yml
├── Child_module/
│   ├── azure_public_ip/
│   ├── azure_resource_Group/
│   ├── azure_subnet/
│   ├── azure_virtual_machine/
│   └── azure_virtual_network/
├── environment/
│   ├── Nextops_Dev/       # Environment used by the pipeline
│   ├── Nextops_qa/
│   └── Nextops_prod/
└── nextops-dashboard_code/
    ├── src/
    ├── Dockerfile
    ├── nginx.conf
    ├── package.json
    └── README.md          # Manual VM deployment guide
```

## Azure DevOps requirements

Configure these resources before running the pipeline:

| Resource | Name referenced by YAML | Purpose |
| --- | --- | --- |
| Agent pool | `New Self Hosted Agent` | Runs the pipeline jobs on a self-hosted Windows agent |
| Azure Resource Manager service connection | `Awaniahcom` | Authenticates Terraform and the AzureRM backend |
| SSH service connection | `nextop-dev-2012` | Connects to the Dev VM for Nginx setup and deployment |
| Azure DevOps environment | `Dev` | Deployment target for the final stage |

Also ensure the agent can reach Azure and the VM, and that the Terraform Azure DevOps task extension is available. The Terraform backend configured by the pipeline uses Azure Storage (resource group `rg-test1`, storage account `rgtest122`, container `new-cont`, key `cont.tfstate`); provision this storage and grant the service connection the required permissions.

### Pipeline stages

1. **`terraform`** — Initializes the AzureRM backend and runs Terraform validation, plan, show, and apply against `environment/Nextops_Dev`. It then installs Nginx on the VM and adjusts web-root ownership.
2. **`builtstage`** — Installs Node.js 20.x, installs dependencies in `nextops-dashboard_code/`, runs the production build, and publishes `dist/`.
3. **`deploystage`** — Downloads the build artifact and copies its files to `/var/www/html` over SSH. The task is configured to clean the target folder before copying.

### Pipeline issues to resolve

The current YAML has two configuration inconsistencies that can prevent a successful run:

- The `terraform validate` task does not set `workingDirectory`. The Terraform root module is `environment/Nextops_Dev`, while the repository root has no Terraform configuration. Set the task's working directory to the same Dev module used by the other Terraform commands.
- The build stage uses `PublishBuildArtifacts@1`, but the deployment stage uses `DownloadPipelineArtifact@2`. These task families use different artifact types. Use a matching publish/download pair (for example, `PublishPipelineArtifact@1` with `DownloadPipelineArtifact@2`, or the corresponding Build Artifact download task).

Confirm these are corrected and validate the pipeline in Azure DevOps before treating the workflow as operational.

## Terraform

The Dev root module pins the AzureRM provider to `5.16.0` and composes modules for the resource group, virtual network, subnet, public IP, network security group, network interface, and Linux VM. The VM module currently allows inbound TCP 80 and SSH (TCP 22, restricted by `ssh_allowed_cidr`).

To inspect or plan the Dev configuration locally:

```bash
cd environment/Nextops_Dev
terraform init
terraform validate
terraform plan
```

The pipeline supplies Azure Storage backend settings during initialization. A local `terraform init` must be configured for the intended backend; otherwise Terraform may use local state. Before running `plan` or `apply`, ensure the working directory, credentials, variables, and state backend match the intended environment. Applying Terraform can create billable Azure resources.

The QA and Prod directories are present, but this pipeline does not target them.

### Terraform security

- Keep credentials and sensitive values out of source control. Supply them through protected pipeline variables, a secret store, or another approved mechanism.
- Prefer SSH key authentication for VM administration. The current VM configuration enables password authentication; review this before using it beyond a controlled development environment.
- Treat Terraform state and state backups as sensitive: they may contain credentials or other secret values. Store remote state in a restricted Azure Storage account and do not publish state files.
- Restrict `ssh_allowed_cidr` to trusted addresses; avoid exposing SSH to the public internet.

## Frontend development

The frontend uses React 19, TypeScript 6, Vite 8, Tailwind CSS 4, React Router, Recharts, Leaflet, and Three.js / React Three Fiber. The `package-lock.json` is checked in; use `npm ci` for a reproducible local install.

Prerequisites: Node.js 20.19+ or 22.12+ and npm.

```bash
cd nextops-dashboard_code
npm ci
npm run dev
```

Available scripts:

| Command | Description |
| --- | --- |
| `npm run dev` | Start the Vite development server |
| `npm run lint` | Run ESLint |
| `npm run build` | Type-check with `tsc -b` and create the production bundle in `dist/` |
| `npm run preview` | Preview the production bundle locally |

### API configuration

The API base URLs are read from `src/config/api.ts`. These defaults are used when the corresponding environment variables are not set:

```dotenv
VITE_API_BASE_URL=https://api.nextops.live
VITE_COPILOT_API_BASE_URL=https://ai.nextops.live
```

For local overrides, create a `.env.local` file in `nextops-dashboard_code/`. Vite variables are embedded in the client bundle at build time; do not put secrets in `VITE_*` variables.

### Docker

The frontend Dockerfile builds the application and serves the static output with Nginx:

```bash
cd nextops-dashboard_code
docker build -t nextops-dashboard .
docker run --rm -p 8080:80 nextops-dashboard
```

Open `http://localhost:8080`. See [`nextops-dashboard_code/README.md`](nextops-dashboard_code/README.md) for the manual Azure VM deployment guide.

## Operational notes

- The deployment replaces the contents of `/var/www/html`; keep unrelated site content out of that directory.
- The Azure NSG and any host firewall must allow HTTP traffic to the VM. SSH should remain restricted to trusted source addresses.
- The Dev pipeline provisions infrastructure and deploys the frontend; application APIs are external services and must be reachable from the user's browser.
