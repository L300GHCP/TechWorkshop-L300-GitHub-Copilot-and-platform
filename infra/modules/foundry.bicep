@description('The name of the AI Foundry hub')
param hubName string

@description('The location for the AI Foundry hub')
param location string = resourceGroup().location

@description('Tags to apply to the resource')
param tags object = {}

@description('The resource ID of the Application Insights instance')
param appInsightsId string

@description('The resource ID of the Container Registry')
param containerRegistryId string

@description('The name of the AI Foundry project')
param projectName string

// AI Foundry Hub (formerly known as AI Studio Hub)
resource aiHub 'Microsoft.MachineLearningServices/workspaces@2024-04-01' = {
  name: hubName
  location: location
  tags: tags
  kind: 'Hub'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    friendlyName: hubName
    description: 'AI Foundry Hub for ZavaStorefront'
    applicationInsights: appInsightsId
    containerRegistry: containerRegistryId
    publicNetworkAccess: 'Enabled'
  }
}

// AI Foundry Project
resource aiProject 'Microsoft.MachineLearningServices/workspaces@2024-04-01' = {
  name: projectName
  location: location
  tags: tags
  kind: 'Project'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    friendlyName: projectName
    description: 'AI Foundry Project for ZavaStorefront with GPT-4 and Phi'
    hubResourceId: aiHub.id
    publicNetworkAccess: 'Enabled'
  }
}

@description('The resource ID of the AI Foundry Hub')
output hubId string = aiHub.id

@description('The name of the AI Foundry Hub')
output hubName string = aiHub.name

@description('The resource ID of the AI Foundry Project')
output projectId string = aiProject.id

@description('The name of the AI Foundry Project')
output projectName string = aiProject.name
