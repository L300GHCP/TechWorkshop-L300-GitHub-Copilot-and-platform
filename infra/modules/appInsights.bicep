@description('The name of the Application Insights instance')
param appInsightsName string

@description('The location for the Application Insights instance')
param location string = resourceGroup().location

@description('Tags to apply to the resource')
param tags object = {}

@description('The resource ID of the Log Analytics workspace')
param workspaceResourceId string

@description('The application type')
@allowed([
  'web'
  'other'
])
param applicationType string = 'web'

resource applicationInsights 'Microsoft.Insights/components@2020-02-02' = {
  name: appInsightsName
  location: location
  tags: tags
  kind: applicationType
  properties: {
    Application_Type: applicationType
    WorkspaceResourceId: workspaceResourceId
    Flow_Type: 'Bluefield'
    Request_Source: 'rest'
  }
}

@description('The resource ID of the Application Insights instance')
output id string = applicationInsights.id

@description('The name of the Application Insights instance')
output name string = applicationInsights.name

@description('The instrumentation key of the Application Insights instance')
output instrumentationKey string = applicationInsights.properties.InstrumentationKey

@description('The connection string of the Application Insights instance')
output connectionString string = applicationInsights.properties.ConnectionString
