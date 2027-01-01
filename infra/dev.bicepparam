using './main.bicep'

// dev environment -> rg-dev
param environment = 'dev'
param appSuffix = '3500'
param sqlAdminLogin = 'devopslabadmin'
param sqlAdminPassword = readEnvironmentVariable('SQL_ADMIN_PASSWORD')
param planSkuName = 'F1'
param planSkuTier = 'Free'
