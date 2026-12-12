#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
approaches_dir="$repo_root/exercises/practice/leap/.approaches"
tmpdir="$(mktemp -d /tmp/leap-check.XXXXXX)"
trap 'rm -rf "$tmpdir"' EXIT

cp -R "$repo_root/exercises/practice/leap/." "$tmpdir/"

mapfile -t slugs < <(jq -r '.approaches[].slug' "$approaches_dir/config.json")

overall_status=0
for slug in "${slugs[@]}"; do
    snippet="$approaches_dir/$slug/snippet.txt"
    echo "=== Testing approach: $slug ==="
    {
        echo "#!/usr/bin/env bash"
        cat "$snippet"
    } > "$tmpdir/leap.sh"

    if ! (cd "$tmpdir" && BATS_RUN_SKIPPED=true bats leap.bats); then
        echo "FAILED: $slug" >&2
        overall_status=1
    fi
    echo
done

exit "$overall_status"
