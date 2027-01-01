// Subscription-scope bootstrap: creates the two resource groups (rg-dev and rg-prod).
// Run once from your machine:
//   az deployment sub create --location westcentralus --template-file infra/bootstrap.bicep
targetScope = 'subscription'

@description('Azure region for both resource groups.')
param location string = 'westcentralus'

param projectName string = 'devops-lab'

var commonTags = {
  project: projectName
  managedBy: 'bicep'
}

resource rgDev 'Microsoft.Resources/resourceGroups@2022-09-01' = {
  name: 'rg-dev'
  location: location
  tags: union(commonTags, { environment: 'dev' })
}

resource rgProd 'Microsoft.Resources/resourceGroups@2022-09-01' = {
  name: 'rg-prod'
  location: location
  tags: union(commonTags, { environment: 'prod' })
}
