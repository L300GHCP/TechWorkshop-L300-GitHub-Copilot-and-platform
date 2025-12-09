targetScope = 'resourceGroup'

@description('The environment name (e.g., dev, staging, prod)')
@minLength(1)
@maxLength(64)
param environmentName string

@description('The primary location for all resources')
param location string = resourceGroup().location

@description('The unique suffix for resource names')
param resourceNameSuffix string = uniqueString(resourceGroup().id)

@description('The docker image and tag to deploy')
param dockerImageAndTag string = 'mcr.microsoft.com/appsvc/staticsite:latest'

@description('Tags to apply to all resources')
param tags object = {}

// Generate resource names
var abbrs = {
  containerRegistry: 'cr'
  appServicePlan: 'asp'
  appService: 'app'
  logAnalytics: 'log'
  appInsights: 'appi'
  aiHub: 'hub'
  aiProject: 'proj'
}

var resourceNames = {
  containerRegistry: '${abbrs.containerRegistry}${environmentName}${resourceNameSuffix}'
  appServicePlan: '${abbrs.appServicePlan}-${environmentName}-${resourceNameSuffix}'
  appService: '${abbrs.appService}-zavastorefront-${environmentName}-${resourceNameSuffix}'
  logAnalytics: '${abbrs.logAnalytics}-${environmentName}-${resourceNameSuffix}'
  appInsights: '${abbrs.appInsights}-${environmentName}-${resourceNameSuffix}'
  aiHub: '${abbrs.aiHub}-${environmentName}-${resourceNameSuffix}'
  aiProject: '${abbrs.aiProject}-${environmentName}-${resourceNameSuffix}'
}

// Deploy Log Analytics workspace
module logAnalytics 'modules/logAnalytics.bicep' = {
  name: 'logAnalytics-deployment'
  params: {
    workspaceName: resourceNames.logAnalytics
    location: location
    tags: tags
    sku: 'PerGB2018'
    retentionInDays: 30
  }
}

// Deploy Application Insights
module appInsights 'modules/appInsights.bicep' = {
  name: 'appInsights-deployment'
  params: {
    appInsightsName: resourceNames.appInsights
    location: location
    tags: tags
    workspaceResourceId: logAnalytics.outputs.id
    applicationType: 'web'
  }
}

// Deploy Azure Container Registry
module acr 'modules/acr.bicep' = {
  name: 'acr-deployment'
  params: {
    acrName: resourceNames.containerRegistry
    location: location
    tags: tags
    sku: 'Basic'
    adminUserEnabled: false
  }
}

// Deploy App Service Plan
module appServicePlan 'modules/appServicePlan.bicep' = {
  name: 'appServicePlan-deployment'
  params: {
    appServicePlanName: resourceNames.appServicePlan
    location: location
    tags: tags
    sku: 'B1'
    kind: 'Linux'
  }
}

// Deploy App Service (Web App for Containers)
module appService 'modules/appService.bicep' = {
  name: 'appService-deployment'
  params: {
    appServiceName: resourceNames.appService
    location: location
    tags: tags
    appServicePlanId: appServicePlan.outputs.id
    acrLoginServer: acr.outputs.loginServer
    dockerImageAndTag: dockerImageAndTag
    appInsightsConnectionString: appInsights.outputs.connectionString
    appInsightsInstrumentationKey: appInsights.outputs.instrumentationKey
  }
}

// Assign AcrPull role to App Service managed identity
module acrRoleAssignment 'modules/roleAssignment.bicep' = {
  name: 'acrRoleAssignment-deployment'
  params: {
    acrId: acr.outputs.id
    principalId: appService.outputs.principalId
    principalType: 'ServicePrincipal'
  }
}

// Deploy AI Foundry (Hub and Project)
module foundry 'modules/foundry.bicep' = {
  name: 'foundry-deployment'
  params: {
    hubName: resourceNames.aiHub
    projectName: resourceNames.aiProject
    location: location
    tags: tags
    appInsightsId: appInsights.outputs.id
    containerRegistryId: acr.outputs.id
  }
}

// Outputs
@description('The name of the resource group')
output resourceGroupName string = resourceGroup().name

@description('The location of the resources')
output location string = location

@description('The name of the Azure Container Registry')
output containerRegistryName string = acr.outputs.name

@description('The login server of the Azure Container Registry')
output containerRegistryLoginServer string = acr.outputs.loginServer

@description('The name of the App Service')
output appServiceName string = appService.outputs.name

@description('The default hostname of the App Service')
output appServiceHostname string = appService.outputs.defaultHostname

@description('The URL of the deployed application')
output applicationUrl string = 'https://${appService.outputs.defaultHostname}'

@description('The name of the Application Insights instance')
output appInsightsName string = appInsights.outputs.name

@description('The name of the AI Foundry Hub')
output aiHubName string = foundry.outputs.hubName

@description('The name of the AI Foundry Project')
output aiProjectName string = foundry.outputs.projectName

// AZD-specific outputs (uppercase for environment variables)
output AZURE_RESOURCE_GROUP string = resourceGroup().name
output AZURE_CONTAINER_REGISTRY_NAME string = acr.outputs.name
output AZURE_APP_SERVICE_NAME string = appService.outputs.name
output SERVICE_WEB_ENDPOINT_URL string = 'https://${appService.outputs.defaultHostname}'
