using './main.bicep'

// prod environment -> rg-prod
param environment = 'prod'
param appSuffix = '3500'
param sqlAdminLogin = 'devopslabadmin'
param sqlAdminPassword = readEnvironmentVariable('SQL_ADMIN_PASSWORD')
param planSkuName = 'F1'
param planSkuTier = 'Free'
