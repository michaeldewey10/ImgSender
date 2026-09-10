#!/usr/bin/env bash
# Regenerates IconCatalog.lua from the wowdev community listfile.
#
# The listfile is the only practical source of icon *names*: the client can
# enumerate icon fileDataIDs at runtime, but nothing in the API maps an ID back
# to "Spell_Holy_PowerInfusion". ImgSender ships the names and re-checks them
# against the running client, so a slightly stale catalog degrades gracefully.
#
# Usage: tools/generate-icon-catalog.sh [listfile-release-tag]

set -euo pipefail

cd "$(dirname "$0")/.."

tag="${1:-}"
if [ -z "$tag" ]; then
    tag=$(curl -sSL https://api.github.com/repos/wowdev/wow-listfile/releases/latest \
        | sed -n 's/.*"tag_name": "\([0-9]*\)".*/\1/p' | head -1)
fi
if [ -z "$tag" ]; then
    echo "could not determine the listfile release tag" >&2
    exit 1
fi

url="https://github.com/wowdev/wow-listfile/releases/download/$tag/verified-listfile-withcapitals.csv"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

echo "reading $url"
# The full listfile is ~70 MB; filter it in the pipe rather than storing it.
curl -sSL "$url" | grep -i "interface/icons/" | awk -F';' '
    {
        name = $2
        sub(/^[Ii][Nn][Tt][Ee][Rr][Ff][Aa][Cc][Ee]\/[Ii][Cc][Oo][Nn][Ss]\//, "", name)
        sub(/\.[Bb][Ll][Pp]$/, "", name)
        if (name == "" || name ~ /\//) next
        print $1 ";" name
    }
' | sort -f -t';' -k2 > "$work/icons.csv"

count=$(wc -l < "$work/icons.csv" | tr -d ' ')
if [ "$count" -lt 1000 ]; then
    echo "only $count icons parsed, refusing to write the catalog" >&2
    exit 1
fi

{
    sed "s/@TAG@/$tag/g; s/@COUNT@/$count/g" <<'HEADER'
-- ImgSender icon catalog.
--
-- Generated data: every Interface\Icons texture known to the game client,
-- as "<fileDataID>;<icon name>" lines, sorted by name. ImgSender.lua parses
-- this lazily the first time the picker needs it and checks every entry
-- against the icons this client build actually ships, so entries that only
-- exist in other builds are dropped instead of showing as blank tiles.
--
-- Source: wowdev community listfile (verified), release @TAG@.
-- Regenerate with tools/generate-icon-catalog.sh; do not hand-edit.

ImgSenderIconCatalog = {
    source = "wow-listfile @TAG@ (verified)",
    count = @COUNT@,
    chunks = {
HEADER
    awk 'NR%2000==1 { print "[==[" } { print } NR%2000==0 { print "]==]," } END { if (NR%2000 != 0) print "]==]," }' "$work/icons.csv"
    printf '    },\n}\n'
} > IconCatalog.lua

echo "wrote IconCatalog.lua with $count icons"
