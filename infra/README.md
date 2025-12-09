# Azure Infrastructure for ZavaStorefront

This directory contains the Bicep infrastructure-as-code templates and Azure Developer CLI (AZD) configuration for deploying the ZavaStorefront web application to Azure.

## Overview

The infrastructure provisions a complete dev environment in Azure with the following resources:

- **Azure Container Registry (ACR)**: Stores Docker container images for the application
- **Linux App Service**: Hosts the containerized .NET web application
- **App Service Plan (Linux B1)**: Provides compute resources for the App Service
- **Application Insights**: Monitors application performance and logs
- **Log Analytics Workspace**: Centralized logging and monitoring
- **AI Foundry Hub & Project**: Provides access to GPT-4 and Phi models

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Resource Group                           │
│                      (westus3)                               │
│                                                              │
│  ┌──────────────┐     ┌─────────────────┐                  │
│  │   Azure      │────▶│  App Service    │                  │
│  │  Container   │     │  (Linux/Docker) │                  │
│  │  Registry    │     │                 │                  │
│  │  (Basic)     │     │  Managed        │                  │
│  └──────────────┘     │  Identity       │                  │
│         │             │  + AcrPull      │                  │
│         │             └─────────────────┘                  │
│         │                      │                           │
│         │                      ▼                           │
│         │             ┌─────────────────┐                  │
│         │             │  Application    │                  │
│         │             │   Insights      │                  │
│         │             └─────────────────┘                  │
│         │                      │                           │
│         │                      ▼                           │
│         │             ┌─────────────────┐                  │
│         │             │  Log Analytics  │                  │
│         │             │   Workspace     │                  │
│         └────────────▶└─────────────────┘                  │
│                                                             │
│                      ┌─────────────────┐                   │
│                      │  AI Foundry Hub │                   │
│                      │   + Project     │                   │
│                      │  (GPT-4, Phi)   │                   │
│                      └─────────────────┘                   │
└─────────────────────────────────────────────────────────────┘
```

## Key Features

### No Local Docker Required
- Uses `az acr build` to build Docker images in the cloud
- App Service pulls images from ACR using managed identity (RBAC)
- No need to install Docker locally

### Security Best Practices
- **Managed Identity**: App Service uses system-assigned managed identity
- **RBAC**: AcrPull role assignment for secure image pulling
- **No passwords**: No registry credentials stored in App Service settings
- **HTTPS Only**: Enforced at App Service level
- **TLS 1.2+**: Minimum TLS version enforced

### Monitoring & Observability
- Application Insights integrated with App Service
- Automatic instrumentation for .NET applications
- Log Analytics for centralized logging
- Connection string configured via app settings

### AI Integration
- AI Foundry Hub and Project provisioned in westus3
- Access to GPT-4 and Phi models
- Integrated with ACR and Application Insights

## Prerequisites

- Azure CLI (`az`) installed and authenticated
- Azure Developer CLI (`azd`) installed
- Bicep CLI (included with Azure CLI)
- An Azure subscription with appropriate permissions
- Quota for AI Foundry resources in westus3

## Project Structure

```
infra/
├── main.bicep              # Main orchestration template
├── main.bicepparam         # Parameter file for azd
├── README.md               # This file
└── modules/
    ├── acr.bicep           # Azure Container Registry module
    ├── appService.bicep    # App Service (Web App for Containers) module
    ├── appServicePlan.bicep# App Service Plan module
    ├── appInsights.bicep   # Application Insights module
    ├── logAnalytics.bicep  # Log Analytics Workspace module
    └── foundry.bicep       # AI Foundry Hub and Project module
```

## Deployment

### Using Azure Developer CLI (Recommended)

1. **Initialize AZD** (if not already done):
   ```bash
   azd init
   ```

2. **Preview the deployment**:
   ```bash
   azd provision --preview
   ```

3. **Deploy infrastructure and application**:
   ```bash
   azd up
   ```

   This command will:
   - Provision all Azure resources
   - Build the Docker image in ACR
   - Deploy the container to App Service

### Using Azure CLI Directly

1. **Create a resource group**:
   ```bash
   az group create --name rg-zavastorefront-dev --location westus3
   ```

2. **Deploy the Bicep template**:
   ```bash
   az deployment group create \
     --resource-group rg-zavastorefront-dev \
     --template-file infra/main.bicep \
     --parameters infra/main.bicepparam
   ```

## Building and Deploying Container Images

### Build Image in Azure (No Local Docker)

```bash
# Set variables
ACR_NAME=$(az deployment group show \
  --resource-group rg-zavastorefront-dev \
  --name main \
  --query properties.outputs.containerRegistryName.value -o tsv)

# Build and push image using ACR
az acr build \
  --registry $ACR_NAME \
  --image zavastorefront:latest \
  --file Dockerfile \
  ./src
```

### Update App Service with New Image

```bash
# Get App Service name
APP_NAME=$(az deployment group show \
  --resource-group rg-zavastorefront-dev \
  --name main \
  --query properties.outputs.appServiceName.value -o tsv)

# Update App Service
az webapp config container set \
  --name $APP_NAME \
  --resource-group rg-zavastorefront-dev \
  --docker-custom-image-name ${ACR_NAME}.azurecr.io/zavastorefront:latest
```

## Configuration

### Environment Variables

The infrastructure uses these environment variables (set by AZD):
- `AZURE_ENV_NAME`: Environment name (default: "dev")
- `AZURE_LOCATION`: Azure region (default: "westus3")

### Resource Naming

Resources follow Azure naming conventions:
- Container Registry: `cr<env><suffix>` (alphanumeric only)
- App Service Plan: `asp-<env>-<suffix>`
- App Service: `app-zavastorefront-<env>-<suffix>`
- Log Analytics: `log-<env>-<suffix>`
- Application Insights: `appi-<env>-<suffix>`
- AI Hub: `hub-<env>-<suffix>`
- AI Project: `proj-<env>-<suffix>`

### Tags

All resources are tagged with:
- `azd-env-name`: Environment name
- `application`: "zavastorefront"
- `environment`: Environment type

## Outputs

After deployment, the following outputs are available:

- `resourceGroupName`: Name of the resource group
- `containerRegistryName`: Name of the ACR
- `containerRegistryLoginServer`: ACR login server URL
- `appServiceName`: Name of the App Service
- `appServiceHostname`: Default hostname of the App Service
- `applicationUrl`: Full HTTPS URL of the deployed application
- `appInsightsName`: Name of Application Insights instance
- `aiHubName`: Name of AI Foundry Hub
- `aiProjectName`: Name of AI Foundry Project

View outputs:
```bash
az deployment group show \
  --resource-group rg-zavastorefront-dev \
  --name main \
  --query properties.outputs
```

## Cost Considerations

This configuration uses minimal-cost SKUs suitable for development:

- **App Service Plan**: B1 (Basic) - ~$13.14/month
- **Container Registry**: Basic - ~$5/month
- **Application Insights**: Pay-as-you-go (first 5GB free)
- **Log Analytics**: Pay-as-you-go (first 5GB free)
- **AI Foundry**: Varies by usage

**Total estimated cost**: ~$20-30/month for dev workload

## Troubleshooting

### Common Issues

1. **ACR Pull Permission Denied**
   - Ensure the role assignment has propagated (can take up to 5 minutes)
   - Verify managed identity is enabled on App Service
   - Check that `acrUseManagedIdentityCreds` is set to `true`

2. **AI Foundry Quota Issues**
   - Verify your subscription has quota for AI services in westus3
   - Request quota increase if needed via Azure Portal

3. **Deployment Failures**
   - Check resource naming constraints (ACR name must be alphanumeric)
   - Verify region availability for all services
   - Review deployment logs: `az deployment group show`

### Logs and Monitoring

View application logs:
```bash
az webapp log tail --name <app-name> --resource-group <rg-name>
```

View Application Insights in Azure Portal for detailed telemetry.

## Cleanup

Remove all resources:
```bash
azd down
```

Or manually:
```bash
az group delete --name rg-zavastorefront-dev --yes
```

## Security Considerations

- Managed identity eliminates password storage
- RBAC provides least-privilege access
- HTTPS enforced for all traffic
- TLS 1.2 minimum version
- Network security can be enhanced with Private Endpoints (requires Premium SKUs)

## Next Steps

1. Configure CI/CD pipeline for automated deployments
2. Set up staging environment
3. Configure custom domain and SSL certificate
4. Enable autoscaling for production
5. Implement Private Endpoints for enhanced security
6. Configure AI model deployments in AI Foundry

## References

- [Azure Developer CLI Documentation](https://learn.microsoft.com/azure/developer/azure-developer-cli/)
- [Bicep Documentation](https://learn.microsoft.com/azure/azure-resource-manager/bicep/)
- [App Service Managed Identity](https://learn.microsoft.com/azure/app-service/overview-managed-identity)
- [Azure Container Registry Authentication](https://learn.microsoft.com/azure/container-registry/container-registry-authentication-managed-identity)
- [AI Foundry Documentation](https://learn.microsoft.com/azure/ai-foundry/)
