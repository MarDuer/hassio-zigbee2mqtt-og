#!/usr/bin/env bash
# Take over the latest official release and apply scripts/overrides.jq.
# Needs git, curl, jq and an authenticated gh.
set -euo pipefail

upstream="zigbee2mqtt/hassio-zigbee2mqtt"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target="$root/zigbee2mqtt_og"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

fail() {
  echo "ERROR: $*" >&2
  exit 1
}

tag="$(gh api "repos/$upstream/releases/latest" --jq .tag_name)"
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+-[0-9]+$ ]] || fail "unexpected release tag '$tag'"

git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$tag" \
  "https://github.com/$upstream.git" "$tmp/upstream"
source="$tmp/upstream/zigbee2mqtt"

# Stop if upstream changed something the overrides rely on.
jq -e '
  .slug == "zigbee2mqtt"
  and (.image | test("^ghcr\\.io/zigbee2mqtt/[a-z0-9-]+-\\{arch\\}$"))
  and (.options | has("data_path"))
  and (.schema.mqtt | has("base_topic"))
  and (.ports | has("8485/tcp"))
' "$source/config.json" >/dev/null ||
  fail "the official config.json changed its structure, check scripts/overrides.jq"

version="$(jq -r .version "$source/config.json")"
[[ "v$version" == "$tag" ]] || fail "release $tag contains version $version"

# Upstream publishes the release before its images are built.
image="$(jq -r .image "$source/config.json")"
accept="application/vnd.oci.image.index.v1+json"
accept+=", application/vnd.oci.image.manifest.v1+json"
accept+=", application/vnd.docker.distribution.manifest.list.v2+json"
accept+=", application/vnd.docker.distribution.manifest.v2+json"
while read -r arch; do
  name="${image/\{arch\}/$arch}"
  name="${name#ghcr.io/}"
  token="$(curl -fsS --retry 3 "https://ghcr.io/token?scope=repository:$name:pull" | jq -r .token)"
  status="$(curl -sS --retry 3 -o /dev/null -w '%{http_code}' \
    -H "Authorization: Bearer $token" -H "Accept: $accept" \
    "https://ghcr.io/v2/$name/manifests/$version")"
  case "$status" in
    200) ;;
    404)
      echo "Image $name:$version is not available yet, trying again on the next run."
      exit 0
      ;;
    *) fail "registry answered $status for $name:$version" ;;
  esac
done < <(jq -r '.arch[]' "$source/config.json")

mkdir -p "$target"
jq -f "$root/scripts/overrides.jq" "$source/config.json" >"$tmp/config.json"
cp "$tmp/config.json" "$target/config.json"
cp "$source"/{CHANGELOG.md,DOCS.md,icon.png,logo.png} "$target/"
echo "Synchronized with $tag."
