#!/usr/bin/env bash

set -eu
set -o pipefail

usage() {
	cat >&2 <<EOF
Print the image repository kernel images are pushed to, without a tag. It is
derived from the GitHub repository the 'origin' remote points at, so forks
publish to their own namespace: github.com/cilium/ci-kernels yields
ghcr.io/cilium/ci-kernels.

Set IMAGE in the environment to override.

Usage: $0
EOF
	exit 1
}

if [ $# -ne 0 ]; then
	usage
fi

if [ -n "${IMAGE:-}" ]; then
	echo "$IMAGE"
	exit 0
fi

cd "$(dirname "$0")/.."

url="$(git remote get-url origin)"
url="${url%/}"
url="${url%.git}"

# Matches both git@github.com:owner/repo and https://github.com/owner/repo.
readonly pattern='github\.com[:/]([^/]+/[^/]+)$'
if [[ ! "$url" =~ $pattern ]]; then
	# Don't print the URL, it may contain credentials.
	echo "Error: remote 'origin' is not a GitHub repository, set IMAGE instead." >&2
	exit 1
fi

# GitHub owners and repositories may contain uppercase, image references can't.
echo "ghcr.io/${BASH_REMATCH[1]}" | tr '[:upper:]' '[:lower:]'
