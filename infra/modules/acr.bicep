@description('The name of the Azure Container Registry')
param acrName string

@description('The location for the Azure Container Registry')
param location string = resourceGroup().location

@description('Tags to apply to the resource')
param tags object = {}

@description('The SKU of the Azure Container Registry')
@allowed([
  'Basic'
  'Standard'
  'Premium'
])
param sku string = 'Basic'

@description('Enable admin user for the registry')
param adminUserEnabled bool = false

resource containerRegistry 'Microsoft.ContainerRegistry/registries@2023-01-01-preview' = {
  name: acrName
  location: location
  tags: tags
  sku: {
    name: sku
  }
  properties: {
    adminUserEnabled: adminUserEnabled
    publicNetworkAccess: 'Enabled'
    networkRuleBypassOptions: 'AzureServices'
    zoneRedundancy: 'Disabled'
  }
}

@description('The resource ID of the Azure Container Registry')
output id string = containerRegistry.id

@description('The name of the Azure Container Registry')
output name string = containerRegistry.name

@description('The login server of the Azure Container Registry')
output loginServer string = containerRegistry.properties.loginServer
