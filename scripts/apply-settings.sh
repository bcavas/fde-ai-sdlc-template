#!/usr/bin/env bash
# Applies the GitHub settings this template relies on, which can't be committed as files.
# Usage: scripts/apply-settings.sh <owner/repo> [--apply]
#   Without --apply it prints what it would do and changes nothing.
#   Run it when a repository is created from the template, and again against the customer's organization after
#   the repository is transferred at handover (a transfer does not move rulesets, environments or org settings).
# Needs: gh (signed in as a repository admin), jq. Reads RELEASE_APPROVERS from .sdlc/config.env.
set -uo pipefail
cd "$(dirname "$0")/.."
repo="${1:-}"; mode="${2:-}"
[[ "$repo" == */* ]] || { echo "Usage: $0 <owner/repo> [--apply]"; exit 2; }
command -v gh >/dev/null && command -v jq >/dev/null || { echo "Needs gh and jq."; exit 2; }
RELEASE_APPROVERS=""
# shellcheck disable=SC1091
. .sdlc/config.env
owner="${repo%%/*}"
dry=1; [ "$mode" = "--apply" ] && dry=0
manual=()
run() { # description, then the gh api arguments
  local what="$1"; shift
  if [ "$dry" -eq 1 ]; then echo "WOULD  $what"; return 0; fi
  if out="$(gh api "$@" 2>&1)"; then echo "DONE   $what"; else echo "FAILED $what: $(head -c 300 <<<"$out")"; manual+=("$what (failed via API; do it in Settings)"); fi
}

echo "Settings for $repo ($([ "$dry" -eq 1 ] && echo 'dry run; add --apply to change them' || echo applying))"

# 1. Repository basics.
run "Repository: squash merge only, delete branches after merge" -X PATCH "repos/$repo" \
  -F allow_squash_merge=true -F allow_merge_commit=false -F allow_rebase_merge=false -F delete_branch_on_merge=true

# 2. Branch ruleset on the default branch: Gate 4 is enforced here.
ruleset="$(jq -n '{
  name: "main: reviewed and verified",
  target: "branch",
  enforcement: "active",
  conditions: { ref_name: { include: ["~DEFAULT_BRANCH"], exclude: [] } },
  rules: [
    { type: "deletion" },
    { type: "non_fast_forward" },
    { type: "pull_request", parameters: {
        required_approving_review_count: 1,
        dismiss_stale_reviews_on_push: true,
        require_code_owner_review: true,
        require_last_push_approval: true,
        required_review_thread_resolution: true } },
    { type: "required_status_checks", parameters: {
        strict_required_status_checks_policy: true,
        required_status_checks: [ { context: "verify" }, { context: "secret-scan" } ] } },
    { type: "copilot_code_review", parameters: { review_on_push: true, review_draft_pull_requests: false } }
  ] }')"
existing="$(gh api "repos/$repo/rulesets" --jq '.[] | select(.name == "main: reviewed and verified") | .id' 2>/dev/null | grep -E '^[0-9]+$' || true)"
if [ -n "$existing" ]; then
  run "Ruleset 'main: reviewed and verified' (update): 1 approval not by the last pusher, code owners, verify + secret-scan required, Copilot review on every push" \
    -X PUT "repos/$repo/rulesets/$existing" --input - <<<"$ruleset"
else
  run "Ruleset 'main: reviewed and verified' (create): 1 approval not by the last pusher, code owners, verify + secret-scan required, Copilot review on every push" \
    -X POST "repos/$repo/rulesets" --input - <<<"$ruleset"
fi

# 3. Production environment: Gate 5. Required reviewer = release approver, self-review blocked, main only.
reviewers="[]"
for a in $RELEASE_APPROVERS; do
  kind="${a%%:*}"; name="${a#*:}"
  if [ "$kind" = team ]; then id="$(gh api "orgs/$owner/teams/$name" --jq .id 2>/dev/null)"; t=Team
  else id="$(gh api "users/$name" --jq .id 2>/dev/null)"; t=User; fi
  if [ -n "$id" ]; then reviewers="$(jq -c --arg t "$t" --argjson id "$id" '. + [{type: $t, id: $id}]' <<<"$reviewers")"
  else echo "WARN   release approver '$a' not found (use user:<login> or team:<slug>)"; fi
done
[ "$reviewers" = "[]" ] && echo "WARN   RELEASE_APPROVERS is empty in .sdlc/config.env: the production environment would have no required reviewer"
env_body="$(jq -n --argjson r "$reviewers" '{
  prevent_self_review: true, reviewers: $r,
  deployment_branch_policy: { protected_branches: true, custom_branch_policies: false } }')"
run "Environment 'production': required reviewers $(jq -c '[.[].id]' <<<"$reviewers"), self-review blocked, protected branches only" \
  -X PUT "repos/$repo/environments/production" --input - <<<"$env_body"

# 4. GitHub security add-ons, only where the organization has them. Failure here is expected without a licence.
run "Secret scanning and push protection (needs GitHub Secret Protection on private repos)" -X PATCH "repos/$repo" \
  --input - <<<'{"security_and_analysis":{"secret_scanning":{"status":"enabled"},"secret_scanning_push_protection":{"status":"enabled"}}}'
run "Dependabot alerts" -X PUT "repos/$repo/vulnerability-alerts"

# 5. Settings with no repository API, for an organization admin.
manual+=(
  "Organization > Copilot > Policies: enable Copilot cloud agent for this repository, and 'Allow use of Copilot CLI billed to the organization' (for .github/workflows/evals.yml)"
  "Organization or repository > Copilot > Cloud agent > Internet access: keep the firewall on; add only the hosts copilot-setup-steps.yml needs"
  "Organization > Copilot > Code review: choose who is billed for reviews (from 2026-12-30 the default is the organization that owns the repository)"
  "Organization and repository > Copilot > Code review: leave 'Allow Copilot approvals to count toward merge requirements' OFF, so Gate 4 always needs a human approval"
  "Organization > Copilot > Models: confirm which models are enabled; the custom agents in .github/agents pin none"
  "Repository > Settings > General: tick 'Template repository' on the template itself (not on engagement repositories)"
)
echo
echo "For an admin to do by hand:"
for m in "${manual[@]}"; do echo "  - $m"; done
