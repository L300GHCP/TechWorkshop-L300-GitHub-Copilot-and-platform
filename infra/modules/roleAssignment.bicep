@description('The resource ID of the Azure Container Registry')
param acrId string

@description('The principal ID of the managed identity')
param principalId string

@description('The type of principal')
@allowed([
  'ServicePrincipal'
  'User'
  'Group'
])
param principalType string = 'ServicePrincipal'

// AcrPull role definition ID
var acrPullRoleDefinitionId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '7f951dda-4ed3-4680-a7ca-43fe172d538d')

// Reference the ACR resource - extract name from resource ID using last segment
resource acr 'Microsoft.ContainerRegistry/registries@2023-01-01-preview' existing = {
  name: last(split(acrId, '/'))
}

resource roleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(acr.id, principalId, acrPullRoleDefinitionId)
  scope: acr
  properties: {
    roleDefinitionId: acrPullRoleDefinitionId
    principalId: principalId
    principalType: principalType
  }
}

@description('The resource ID of the role assignment')
output id string = roleAssignment.id

@description('The name of the role assignment')
output name string = roleAssignment.name
