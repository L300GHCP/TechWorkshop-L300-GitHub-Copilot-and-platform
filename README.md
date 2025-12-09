# Project

This lab guides you through a series of practical exercises focused on modernising Zava's business applications and databases by migrating everything to Azure, leveraging GitHub Enterprise, Copilot, and Azure services. Each exercise is designed to deliver hands-on experience in governance, automation, security, AI integration, and observability, ensuring Zava's transition to Azure is robust, secure, and future-ready.

## ZavaStorefront Application

The ZavaStorefront is a sample ASP.NET Core MVC e-commerce application that demonstrates modern cloud deployment practices. The application is containerized and deployed to Azure using Infrastructure as Code (IaC) with Bicep and Azure Developer CLI (AZD).

### Quick Start

To deploy the ZavaStorefront application to Azure:

```bash
# Install prerequisites: Azure CLI and Azure Developer CLI (azd)
# See DEPLOYMENT.md for detailed instructions

# Clone the repository
git clone https://github.com/your-org/TechWorkshop-L300-GitHub-Copilot-and-platform.git
cd TechWorkshop-L300-GitHub-Copilot-and-platform

# Login to Azure
az login
azd auth login

# Deploy everything with a single command
azd up
```

For detailed deployment instructions, see [DEPLOYMENT.md](./DEPLOYMENT.md).

### Infrastructure

The infrastructure is defined using Bicep templates and includes:

- **Azure Container Registry** - Stores Docker container images
- **App Service (Linux)** - Hosts the containerized web application
- **Application Insights** - Application performance monitoring
- **Log Analytics** - Centralized logging
- **AI Foundry Hub & Project** - Access to GPT-4 and Phi models

Key features:
- ✅ No local Docker required - images built in Azure
- ✅ Managed identity with RBAC for secure image pulling
- ✅ HTTPS-only with TLS 1.2+
- ✅ Integrated monitoring and logging
- ✅ CI/CD ready with GitHub Actions

For infrastructure details, see [infra/README.md](./infra/README.md).

## Contributing

This project welcomes contributions and suggestions.  Most contributions require you to agree to a
Contributor License Agreement (CLA) declaring that you have the right to, and actually do, grant us
the rights to use your contribution. For details, visit https://cla.opensource.microsoft.com.

When you submit a pull request, a CLA bot will automatically determine whether you need to provide
a CLA and decorate the PR appropriately (e.g., status check, comment). Simply follow the instructions
provided by the bot. You will only need to do this once across all repos using our CLA.

This project has adopted the [Microsoft Open Source Code of Conduct](https://opensource.microsoft.com/codeofconduct/).
For more information see the [Code of Conduct FAQ](https://opensource.microsoft.com/codeofconduct/faq/) or
contact [opencode@microsoft.com](mailto:opencode@microsoft.com) with any additional questions or comments.

## Trademarks

This project may contain trademarks or logos for projects, products, or services. Authorized use of Microsoft 
trademarks or logos is subject to and must follow 
[Microsoft's Trademark & Brand Guidelines](https://www.microsoft.com/legal/intellectualproperty/trademarks/usage/general).
Use of Microsoft trademarks or logos in modified versions of this project must not cause confusion or imply Microsoft sponsorship.
Any use of third-party trademarks or logos are subject to those third-party's policies.
