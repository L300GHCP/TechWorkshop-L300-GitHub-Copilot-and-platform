using './main.bicep'

param environmentName = readEnvironmentVariable('AZURE_ENV_NAME', 'dev')
param location = readEnvironmentVariable('AZURE_LOCATION', 'westus3')
param dockerImageAndTag = 'mcr.microsoft.com/appsvc/staticsite:latest'
param tags = {
  'azd-env-name': environmentName
  'application': 'zavastorefront'
  'environment': environmentName
}
