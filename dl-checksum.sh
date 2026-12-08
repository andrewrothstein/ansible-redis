#!/usr/bin/env sh
set -e

MIRROR=https://download.redis.io/releases
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl_ver() {
    local ver=$1
    local file="redis-${ver}.tar.gz"
    local url="${MIRROR}/${file}"
    local lfile="${DIR}/${file}"

    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"; then
        echo "ERROR: failed to download ${url}" >&2
        exit 1
    fi
    local hash
    hash=$(sha256sum "$lfile" | awk '{print $1}')
    rm -f "$lfile"
    if ! printf '%s' "$hash" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "ERROR: no valid sha256 for ${url}" >&2
        exit 1
    fi

    printf "  # %s\n" "$url"
    printf "  '%s': sha256:%s\n" "$ver" "$hash"
}

for v in "${@:-8.12.1}"; do
    dl_ver "$v"
done
