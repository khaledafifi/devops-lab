// Resource-group-scope template: everything that lives inside rg-dev or rg-prod.
// - 1 Linux App Service Plan hosting 2 web apps (API + Angular frontend)
// - 1 Azure SQL logical server + 1 free-tier database
//
// Deploy with a parameter file:
//   SQL_ADMIN_PASSWORD=... az deployment group create -g rg-dev -p infra/dev.bicepparam
targetScope = 'resourceGroup'

@description('Short app name used as prefix for resource names.')
param appName string = 'devopslab'

@description('Deployment environment.')
@allowed(['dev', 'prod'])
param environment string

@description('Short suffix that keeps globally unique names (web apps, SQL server) unique.')
@minLength(2)
@maxLength(8)
param appSuffix string

@description('Azure region for all resources. Defaults to the resource group location.')
param location string = resourceGroup().location

@description('SQL Server administrator login.')
param sqlAdminLogin string = 'devopslabadmin'

@description('SQL Server administrator password (never committed; comes from an environment variable / GitHub secret).')
@secure()
param sqlAdminPassword string

@description('App Service Plan SKU name (F1 = Free tier).')
param planSkuName string = 'F1'

@description('App Service Plan SKU tier.')
param planSkuTier string = 'Free'

var apiAppName = '${appName}-${environment}-api-${appSuffix}'
var webAppName = '${appName}-${environment}-web-${appSuffix}'
var planName = 'asp-${appName}-${environment}'
var sqlServerName = '${appName}-${environment}-sql-${appSuffix}'
var databaseName = appName

// Keep the API in Development for dev (enables OpenAPI) and Production for prod.
var aspNetEnvironment = environment == 'prod' ? 'Production' : 'Development'

var tags = {
  project: 'devops-lab'
  environment: environment
  managedBy: 'bicep'
}

resource plan 'Microsoft.Web/serverfarms@2024-04-01' = {
  name: planName
  location: location
  tags: tags
  kind: 'linux'
  sku: {
    name: planSkuName
    tier: planSkuTier
  }
  properties: {
    reserved: true
  }
}

resource sqlServer 'Microsoft.Sql/servers@2023-08-01' = {
  name: sqlServerName
  location: location
  tags: tags
  properties: {
    administratorLogin: sqlAdminLogin
    administratorLoginPassword: sqlAdminPassword
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
    version: '12.0'
  }
}

// 0.0.0.0 - 0.0.0.0 is the special Azure rule that allows other Azure services
// (here: our App Service) to connect through the SQL firewall.
resource sqlFirewallAllowAzure 'Microsoft.Sql/servers/firewallRules@2023-08-01' = {
  parent: sqlServer
  name: 'AllowAzureServices'
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '0.0.0.0'
  }
}

// Azure SQL free-tier database: 100k vCore-seconds + 32 GB per month, auto-pauses
// when the monthly limit is hit and after 15 minutes of inactivity.
resource database 'Microsoft.Sql/servers/databases@2023-08-01' = {
  parent: sqlServer
  name: databaseName
  location: location
  tags: tags
  sku: {
    name: 'GP_S_Gen5'
    tier: 'GeneralPurpose'
    family: 'Gen5'
    capacity: 2
  }
  properties: {
    createMode: 'Default'
    maxSizeBytes: 34359738368
    requestedBackupStorageRedundancy: 'Local'
    useFreeLimit: true
    freeLimitExhaustionBehavior: 'AutoPause'
  }
}

resource apiApp 'Microsoft.Web/sites@2024-04-01' = {
  name: apiAppName
  location: location
  tags: tags
  kind: 'app,linux'
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'dotnet|11'
      appCommandLine: 'dotnet DevopsLab.Api.dll'
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      alwaysOn: false
      appSettings: [
        {
          name: 'ASPNETCORE_ENVIRONMENT'
          value: aspNetEnvironment
        }
        {
          name: 'ConnectionStrings__DefaultConnection'
          value: 'Server=tcp:${sqlServer.properties.fullyQualifiedDomainName},1432;Initial Catalog=${databaseName};Persist Security Info=False;User ID=${sqlAdminLogin};Password=${sqlAdminPassword};MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=60;'
        }
        {
          name: 'Cors__AllowedOrigins__0'
          value: 'https://${webAppName}.azurewebsites.net'
        }
      ]
    }
  }
}

resource webApp 'Microsoft.Web/sites@2024-04-01' = {
  name: webAppName
  location: location
  tags: tags
  kind: 'app,linux'
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'NODE|24-lts'
      appCommandLine: 'node server.js'
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      alwaysOn: false
      appSettings: [
        {
          name: 'SCM_DO_BUILD_DURING_DEPLOYMENT'
          value: 'false'
        }
      ]
    }
  }
}

output apiAppName string = apiApp.name
output webAppName string = webApp.name
output apiUrl string = 'https://${apiApp.properties.defaultHostName}'
output webAppUrl string = 'https://${webApp.properties.defaultHostName}'
output sqlServerFqdn string = sqlServer.properties.fullyQualifiedDomainName
