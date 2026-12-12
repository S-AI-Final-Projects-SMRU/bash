#!/usr/bin/env bash
set -euo pipefail

BASELINE_COMMIT="c4941b3105923bfb5b7649a42ec38fd88daf5e89"
EXPECTED_ORIGINAL_TESTS=58
EXPECTED_UPDATED_TESTS=59

mode="updated"
if (( $# > 1 )); then
    echo "Usage: $0 [--original]" >&2
    exit 2
elif (( $# == 1 )); then
    if [[ $1 == "--original" ]]; then
        mode="original"
    else
        echo "Usage: $0 [--original]" >&2
        exit 2
    fi
fi

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
clock_dir="$repo_root/exercises/practice/clock"
mutants_dir="$repo_root/work/R05-T003/mutants"

if ! command -v bats >/dev/null 2>&1; then
    echo "ERROR: bats not found in PATH" >&2
    exit 2
fi

timeout_cmd=""
if command -v gtimeout >/dev/null 2>&1; then
    timeout_cmd="gtimeout"
elif command -v timeout >/dev/null 2>&1; then
    timeout_cmd="timeout"
else
    echo "ERROR: neither gtimeout nor timeout found" >&2
    exit 2
fi

shopt -s nullglob
mutants=( "$mutants_dir"/*.sh )
shopt -u nullglob
if (( ${#mutants[@]} < 6 )); then
    echo "ERROR: expected at least 6 mutants in $mutants_dir, found ${#mutants[@]}" >&2
    exit 2
fi

tmpdir="$(mktemp -d /tmp/clock-mutants.XXXXXX)"
trap 'rm -rf "$tmpdir"' EXIT
cp -R "$clock_dir/." "$tmpdir/"

if [[ $mode == "original" ]]; then
    expected_tests=$EXPECTED_ORIGINAL_TESTS
    git -C "$repo_root" show "${BASELINE_COMMIT}:exercises/practice/clock/clock.bats" > "$tmpdir/clock.bats"
else
    expected_tests=$EXPECTED_UPDATED_TESTS
fi

LAST_RC=0
LAST_STATUS="INFRASTRUCTURE_ERROR"

run_suite() {
    local target_script=$1
    local label=$2
    local is_baseline=${3:-0}
    cp "$target_script" "$tmpdir/clock.sh"

    local tap_file="$tmpdir/run.tap"
    local rc=0
    (cd "$tmpdir" && PATH="/opt/homebrew/bin:$PATH" BATS_RUN_SKIPPED=true "$timeout_cmd" 30s bats clock.bats > "$tap_file" 2>&1) || rc=$?

    local total=0 passed=0 failed=0 skipped=0
    local -a failed_names=()

    if [[ -s $tap_file ]]; then
        total=$(grep -E '^1\.\.[0-9]+' "$tap_file" | head -n 1 | sed 's/^1\.\.//' || true)
        passed=$(grep -cE '^ok [0-9]+ ' "$tap_file" || true)
        skipped=$(grep -cE '^ok [0-9]+ .*# skip' "$tap_file" || true)
        passed=$(( passed - skipped ))
        failed=$(grep -cE '^not ok [0-9]+ ' "$tap_file" || true)
        mapfile -t failed_names < <(grep -E '^not ok [0-9]+ ' "$tap_file" | sed -E 's/^not ok [0-9]+ //' || true)
    fi

    local status="INFRASTRUCTURE_ERROR"
    if (( rc == 124 )); then
        status="TIMEOUT"
    elif [[ -n ${total:-} && $total =~ ^[0-9]+$ ]] \
        && (( total == expected_tests && passed + failed + skipped == total )); then
        if (( rc == 0 && failed == 0 && skipped == 0 )); then
            if (( is_baseline == 1 )); then
                status="PASS"
            else
                status="SURVIVED"
            fi
        elif (( failed > 0 && skipped == 0 )); then
            status="KILLED"
        fi
    fi

    printf "%-10s | status=%-20s | exit=%-3d | total=%-2s | passed=%-2d | failed=%-2d | skipped=%-2d | failing_tests=%s\n" \
        "$label" "$status" "$rc" "${total:-0}" "$passed" "$failed" "$skipped" "${failed_names[*]:-none}"
    LAST_RC=$rc
    LAST_STATUS=$status
}

echo "=== Baseline (.meta/example.sh, mode=$mode, expected=$expected_tests) ==="
run_suite "$clock_dir/.meta/example.sh" "baseline" 1
if [[ $LAST_STATUS != "PASS" ]]; then
    echo "ERROR: Baseline failed (status=$LAST_STATUS exit=$LAST_RC); aborting mutant run." >&2
    exit 1
fi

echo
echo "=== Mutants ==="
survived=0
killed=0
timeouts=0
infra_errors=0

for mutant in "${mutants[@]}"; do
    name="$(basename "$mutant" .sh)"
    run_suite "$mutant" "$name" 0
    case $LAST_STATUS in
        SURVIVED)             survived=$(( survived + 1 )) ;;
        KILLED)               killed=$(( killed + 1 )) ;;
        TIMEOUT)              timeouts=$(( timeouts + 1 )) ;;
        INFRASTRUCTURE_ERROR) infra_errors=$(( infra_errors + 1 )) ;;
    esac
done

echo
echo "Summary: total_mutants=${#mutants[@]}, killed=$killed, survived=$survived, timeouts=$timeouts, infrastructure_errors=$infra_errors"

if (( timeouts > 0 || infra_errors > 0 )); then
    exit 1
fi
exit 0
