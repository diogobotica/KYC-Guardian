#!/usr/bin/env bash
# Bootstrap: storage for Terraform state. Run once, never destroyed.
set -euo pipefail
export MSYS_NO_PATHCONV=1 

# Step 1: variables
region="northeurope"
rgName="rg-kyc-tfstate"
stAccName="stkyctfstate7391"
containerName="tfstate"

# Step 2: resource group for the state only
az group create --name "$rgName" --location "$region"

# Step 3: storage account, no access keys, no public blobs
az storage account create \
  --name "$stAccName" \
  --resource-group "$rgName" \
  --location "$region" \
  --sku Standard_LRS \
  --kind StorageV2 \
  --min-tls-version TLS1_2 \
  --https-only true \
  --allow-shared-key-access false \
  --allow-blob-public-access false

# Step 4: blob versioning, so an earlier state file can be recovered
az storage account blob-service-properties update \
  --account-name "$stAccName" \
  --resource-group "$rgName" \
  --enable-versioning true

# Step 5: data role for yourself, on this account only
myId=$(az ad signed-in-user show --query id --output tsv | tr -d '\r')
stId=$(az storage account show --name "$stAccName" --resource-group "$rgName" --query id --output tsv | tr -d '\r')
az role assignment create \
  --assignee-object-id "$myId" \
  --assignee-principal-type User \
  --role "Storage Blob Data Contributor" \
  --scope "$stId"

# Step 6: container, using your sign-in. Retries while the new role takes effect.
for attempt in 1 2 3 4 5 6 7 8 9 10; do
  if az storage container create --name "$containerName" --account-name "$stAccName" --auth-mode login; then
    echo "Bootstrap complete."
    exit 0
  fi
  echo "Attempt $attempt failed, waiting 30 seconds..."
  sleep 30
done
echo "Container not created. Check the role assignment." >&2
exit 1
