#!/usr/bin/env bash

set -euo pipefail

callback_enabled=false
if [[ -n "${HANDCHIPLAB_CALLBACK_URL:-}" || -n "${HANDCHIPLAB_CALLBACK_SECRET:-}" ]]; then
    : "${HANDCHIPLAB_CALLBACK_SECRET:?CI callback secret is not configured}"
    : "${HANDCHIPLAB_CALLBACK_URL:?CI callback URL is not configured}"
    : "${REPOSITORY_ID:?Repository ID is required}"
    : "${COMMIT_SHA:?Commit SHA is required}"
    : "${RUN_ID:?Run ID is required}"
    : "${LOG_URL:?Actions log URL is required}"
    callback_enabled=true
fi

if [[ ! -f .handchiplab/lesson ]]; then
    if [[ "$callback_enabled" == true ]]; then
        printf 'CI callbacks require .handchiplab/lesson.\n' >&2
        exit 1
    fi
    printf 'No lesson configured; checking RTL compilation only.\n'
    exec iverilog -g2012 -tnull rtl/*.sv
fi

lesson=$(tr -d '[:space:]' < .handchiplab/lesson)
case "$lesson" in
    lesson-01|lesson-02) ;;
    *) printf 'Invalid lesson: %s\n' "$lesson" >&2; exit 1 ;;
esac
simulation=(timeout --kill-after=10s 10m make sim "LESSON=$lesson")
if [[ "$callback_enabled" == false ]]; then
    exec "${simulation[@]}"
fi

run_attempt=${RUN_ATTEMPT:-1}
log_file=$(mktemp)
response_file=$(mktemp)
trap 'rm -f "$log_file" "$response_file"' EXIT

report() {
    local result=$1 summary=$2 payload timestamp signature http_status attempt
    payload=$(jq -n \
        --argjson github_repo_id "$REPOSITORY_ID" \
        --arg lesson_code "$lesson" \
        --arg commit_sha "$COMMIT_SHA" \
        --arg external_run_id "$RUN_ID" \
        --argjson run_attempt "$run_attempt" \
        --arg status "$result" \
        --arg summary "$summary" \
        --arg log_url "$LOG_URL" \
        '{github_repo_id: $github_repo_id, lesson_code: $lesson_code, commit_sha: $commit_sha, external_run_id: $external_run_id, run_attempt: $run_attempt, status: $status, summary: $summary, log_url: $log_url}')
    for attempt in 1 2 3; do
        # Refresh the signature on every retry so requests never reuse a stale timestamp.
        timestamp=$(date +%s)
        signature=$(printf '%s' "$timestamp.$payload" | openssl dgst -sha256 -hmac "$HANDCHIPLAB_CALLBACK_SECRET" -r | awk '{print $1}')
        if http_status=$(curl --silent --show-error \
            --connect-timeout 5 --max-time 15 \
            --output "$response_file" --write-out '%{http_code}' \
            --request POST --url "$HANDCHIPLAB_CALLBACK_URL" \
            --header "Content-Type: application/json" \
            --header "X-HandchipLab-Timestamp: $timestamp" \
            --header "X-HandchipLab-Signature: sha256=$signature" \
            --data-binary "$payload"); then
            case "$http_status" in
                2??) printf 'CI callback accepted (%s, attempt %s).\n' "$result" "$run_attempt"; return 0 ;;
                429|5??) ;;
                *) printf 'CI callback rejected (HTTP %s).\n' "$http_status" >&2; return 1 ;;
            esac
        fi
        if [[ "$attempt" -lt 3 ]]; then sleep "$attempt"; fi
    done
    printf 'CI callback failed after 3 attempts (%s).\n' "$result" >&2
    return 1
}

# A temporary notification failure must not prevent the simulation or its final report.
report RUNNING 'GitHub Actions is running the simulation.' || true
trap 'report FAILED "GitHub Actions was interrupted; open the full log and rerun verification." || true; exit 1' INT TERM

set +e
"${simulation[@]}" 2>&1 | tee "$log_file"
test_status=${PIPESTATUS[0]}
set -e

if [[ "$test_status" -eq 0 ]]; then
    result=PASSED
else
    result=FAILED
fi

# Bound decoded Unicode characters as well as raw bytes to stay below the API's 64 KiB limit.
summary=$(tail -c 60000 "$log_file" | jq -Rsr '.[-12000:]')
if ! report "$result" "$summary"; then exit 1; fi
trap - INT TERM
exit "$test_status"
