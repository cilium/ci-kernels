#!/bin/bash
# tidy-image.sh owner package
# This script removes untagged images from a specified container package owned by a GitHub organization or user.

set -euo pipefail

REPOSITORY_OWNER="$1"
PACKAGE_NAME="$2"

# Packages of organizations and users live under different endpoints.
if [ "$(gh api "/users/${REPOSITORY_OWNER}" -q .type)" = "Organization" ]; then
	owner="orgs/${REPOSITORY_OWNER}"
else
	owner="users/${REPOSITORY_OWNER}"
fi

ids=$(gh api -X GET "/${owner}/packages/container/${PACKAGE_NAME}/versions" -F package_type=container -F per_page=100 -q '.[] | select(.metadata.container.tags | length == 0) | .id')

for id in $ids; do
	echo "Deleting untagged image with ID: $id"
	gh api -X DELETE "/${owner}/packages/container/${PACKAGE_NAME}/versions/$id"
done
