# ZavaStorefront Deployment Guide

This guide provides instructions for deploying the ZavaStorefront web application to Azure using Azure Developer CLI (AZD) and Bicep.

## Prerequisites

Before you begin, ensure you have the following installed:

- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) (latest version)
- [Azure Developer CLI (AZD)](https://learn.microsoft.com/azure/developer/azure-developer-cli/install-azd) (latest version)
- [.NET 6 SDK](https://dotnet.microsoft.com/download/dotnet/6.0) (for local development)
- [Git](https://git-scm.com/downloads)

You will also need:
- An Azure subscription with appropriate permissions
- Sufficient quota for AI Foundry resources in the westus3 region

## Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/your-org/TechWorkshop-L300-GitHub-Copilot-and-platform.git
cd TechWorkshop-L300-GitHub-Copilot-and-platform
```

### 2. Login to Azure

```bash
# Login to Azure CLI
az login

# Login to Azure Developer CLI
azd auth login
```

### 3. Initialize AZD (First Time Only)

If this is your first time deploying, initialize AZD:

```bash
azd init
```

When prompted:
- Select "Use code in the current directory"
- Confirm the detected .NET application in `src`
- Accept the default port (5001)

### 4. Preview the Deployment

Before creating resources, preview what will be deployed:

```bash
azd provision --preview
```

You will be prompted for:
- **Environment Name**: A unique name for this deployment (e.g., `zavastore-dev`)
- **Azure Subscription**: Select from your available subscriptions
- **Azure Location**: Choose `westus3` (recommended for AI Foundry access)

The preview will show all resources that will be created:
- Resource Group
- Azure Container Registry
- App Service Plan (Linux B1)
- App Service (Web App for Containers)
- Application Insights
- Log Analytics Workspace
- AI Foundry Hub and Project

### 5. Deploy Everything

Deploy the infrastructure and application:

```bash
azd up
```

This single command will:
1. Provision all Azure resources using Bicep templates
2. Build the Docker container image in Azure Container Registry (no local Docker needed)
3. Deploy the container to App Service
4. Configure managed identity and RBAC permissions
5. Set up Application Insights monitoring

**Note**: The first deployment typically takes 10-15 minutes.

### 6. Access Your Application

After deployment completes, AZD will display the application URL. You can also retrieve it:

```bash
azd env get-values | grep SERVICE_WEB_ENDPOINT_URL
```

Or view all outputs:

```bash
azd env get-values
```

Open the URL in your browser to see the ZavaStorefront application running in Azure!

## Architecture Overview

The deployed infrastructure includes:

```
┌─────────────────────────────────────────────────────────────┐
│              Resource Group (westus3)                        │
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
The deployment uses Azure Container Registry's cloud build feature (`az acr build`), so you don't need Docker installed locally. The build happens entirely in Azure.

### Security Best Practices
- **Managed Identity**: App Service uses system-assigned managed identity
- **RBAC**: AcrPull role assignment for secure container image pulling
- **No Passwords**: No registry credentials stored in configuration
- **HTTPS Only**: All traffic is encrypted
- **TLS 1.2+**: Minimum TLS version enforced

### Monitoring & Observability
- Application Insights automatically integrated
- Real-time performance monitoring
- Distributed tracing
- Custom telemetry

## Common Commands

### Deploy Infrastructure Only
```bash
azd provision
```

### Deploy Application Only (After Infrastructure Exists)
```bash
azd deploy
```

### View Environment Variables
```bash
azd env get-values
```

### View Deployment Outputs
```bash
az deployment group show \
  --resource-group <resource-group-name> \
  --name main \
  --query properties.outputs
```

### Rebuild and Redeploy Application
```bash
# Make your code changes, then:
azd deploy
```

### View Application Logs
```bash
# Get app service name
APP_NAME=$(azd env get-values | grep SERVICE_WEB_NAME | cut -d'=' -f2)
RG_NAME=$(azd env get-values | grep AZURE_RESOURCE_GROUP | cut -d'=' -f2)

# Stream logs
az webapp log tail --name $APP_NAME --resource-group $RG_NAME
```

### Build Image Manually in ACR
```bash
# Get ACR name
ACR_NAME=$(azd env get-values | grep AZURE_CONTAINER_REGISTRY_NAME | cut -d'=' -f2)

# Build and push
az acr build \
  --registry $ACR_NAME \
  --image zavastorefront:latest \
  --file ./Dockerfile \
  ./src
```

## Troubleshooting

### Deployment Failures

1. **Role Assignment Propagation**: If the app can't pull images, wait 5-10 minutes for the role assignment to propagate.

2. **AI Foundry Quota**: Check if your subscription has quota for AI services in westus3:
   ```bash
   az vm list-usage --location westus3 --output table
   ```

3. **Resource Naming**: ACR names must be globally unique and alphanumeric only. If deployment fails, try a different environment name.

4. **View Detailed Logs**:
   ```bash
   azd provision --debug
   ```

### Application Issues

1. **App Not Starting**: Check application logs in Azure Portal or via CLI
2. **404 Errors**: Verify the container is running and the image was deployed correctly
3. **Monitoring**: Use Application Insights in Azure Portal for detailed diagnostics

### Reset and Redeploy

If you need to start fresh:

```bash
# Delete all resources
azd down

# Remove local environment
rm -rf .azure

# Start over
azd up
```

## Cost Management

The default deployment uses minimal-cost SKUs suitable for development:

- **App Service Plan**: B1 (Basic) - ~$13/month
- **Container Registry**: Basic - ~$5/month
- **Application Insights**: Pay-as-you-go (first 5GB free)
- **Log Analytics**: Pay-as-you-go (first 5GB free)
- **AI Foundry**: Pay-as-you-go based on usage

**Estimated monthly cost**: ~$20-30 for light development use

To stop charges when not in use:
```bash
# Stop the app service (doesn't delete resources)
az webapp stop --name <app-name> --resource-group <rg-name>

# Start it again when needed
az webapp start --name <app-name> --resource-group <rg-name>
```

To remove all resources:
```bash
azd down
```

## Customization

### Change Region
Edit `infra/main.bicepparam`:
```bicep
param location = 'eastus'  // Change to your preferred region
```

### Change SKUs
Edit `infra/main.bicep` to modify SKUs:
```bicep
// For production, consider:
sku: 'S1'  // App Service Plan
sku: 'Standard'  // Container Registry
```

### Add Custom Domain
After deployment, configure a custom domain in Azure Portal or via CLI:
```bash
az webapp config hostname add \
  --webapp-name <app-name> \
  --resource-group <rg-name> \
  --hostname www.yourdomain.com
```

## CI/CD Integration

For automated deployments, see [GitHub Actions Workflow Guide](./docs/ci-cd-setup.md).

## Additional Resources

- [Azure Developer CLI Documentation](https://learn.microsoft.com/azure/developer/azure-developer-cli/)
- [Bicep Documentation](https://learn.microsoft.com/azure/azure-resource-manager/bicep/)
- [App Service Documentation](https://learn.microsoft.com/azure/app-service/)
- [Azure Container Registry Documentation](https://learn.microsoft.com/azure/container-registry/)
- [AI Foundry Documentation](https://learn.microsoft.com/azure/ai-foundry/)
- [Infrastructure Details](./infra/README.md)

## Support

For issues or questions:
1. Check the [Troubleshooting](#troubleshooting) section
2. Review Azure resource logs in the Portal
3. Open an issue in this repository

## Next Steps

After successful deployment:
1. ✅ Configure custom domain and SSL certificate
2. ✅ Set up CI/CD pipeline for automated deployments
3. ✅ Configure autoscaling for production workloads
4. ✅ Enable Private Endpoints for enhanced security
5. ✅ Deploy AI models in AI Foundry and integrate with the application
6. ✅ Set up monitoring alerts and dashboards
