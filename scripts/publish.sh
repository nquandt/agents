#!/usr/bin/env bash
# Publish the agent definitions to Agent Plane's POC file share (/data/registry) and restart Agent Plane.
# The workflow publish.yml runs this on a push to main; a person with access can run it too.
# Needs: az (signed in, with "Storage File Data Privileged Contributor" on the storage account and the
# "Agent Plane registry publisher" rights on the container app), bun.
set -euo pipefail
export MSYS_NO_PATHCONV=1

RG=${AGENTPLANE_RG:-rg-agentplane}
APP=agentplane
SHARE=agentplane

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
bun tools/agentplane.js check .

storage=$(az storage account list -g "$RG" --query "[?starts_with(name, 'agentplanest')].name | [0]" -o tsv)
[ -n "$storage" ] || { echo "publish: no storage account in $RG" >&2; exit 1; }
rev=$(git rev-parse --short HEAD)

# Upload to a new folder, then point registry at it: Agent Plane reads the registry only at start.
stage=.publish   # relative: az on Windows does not read a POSIX path
rm -rf "$stage"; mkdir -p "$stage"
trap 'rm -rf "$stage"' EXIT
cp -r agents pools.yaml "$stage"/
echo "$rev" > "$stage/REVISION"
dest="registry"
az storage file delete-batch --account-name "$storage" --source "$SHARE" --pattern "$dest/*" --auth-mode login --enable-file-backup-request-intent -o none 2>/dev/null || true
az storage directory create --account-name "$storage" --share-name "$SHARE" -n "$dest" --auth-mode login --enable-file-backup-request-intent -o none
az storage file upload-batch --account-name "$storage" --destination "$SHARE/$dest" --source "$stage" --auth-mode login --enable-file-backup-request-intent -o none
echo "publish: uploaded $rev to $storage/$SHARE/$dest"

if az containerapp show -g "$RG" -n "$APP" -o none 2>/dev/null; then
  revision=$(az containerapp show -g "$RG" -n "$APP" --query properties.latestRevisionName -o tsv)
  az containerapp revision restart -g "$RG" -n "$APP" --revision "$revision" -o none
  echo "publish: restarted $APP ($revision)"
fi
