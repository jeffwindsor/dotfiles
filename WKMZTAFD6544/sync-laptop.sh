#!/bin/bash
# Set up a new laptop from remote sources. Safe to re-run: existing clones are skipped.
set -u

SOURCE="${SOURCE:-$HOME/Source}"

# Same layout as git-clone() in dotfiles git/.config/zsh/user-modules/git.zsh:
# $SOURCE/<host>/<repo path>, with a trailing .git removed.
clone() {
  local repo_url="$1"
  local git_host repo_path
  if [[ "$repo_url" =~ ^git@([^:]+):(.+)$ ]]; then
    git_host="${BASH_REMATCH[1]}"
    repo_path="${BASH_REMATCH[2]}"
  elif [[ "$repo_url" =~ ^https?://([^/]+)/(.+)$ ]]; then
    git_host="${BASH_REMATCH[1]}"
    repo_path="${BASH_REMATCH[2]}"
  else
    echo "Invalid git URL format: $repo_url"
    return 1
  fi
  repo_path="${repo_path%.git}"
  local target="$SOURCE/$git_host/$repo_path"
  if [ -d "$target/.git" ]; then
    echo "skip (exists): $target"
    return 0
  fi
  git clone "$repo_url" "$target"
}

# --- Directories ---
mkdir -p "$SOURCE"

# --- github.com ---
clone git@github.com:jeffwindsor/dotfiles

# --- gitlab.cj.dev/empire ---
clone git@gitlab.cj.dev:empire/altair/altair-financial-update-requester.git
clone git@gitlab.cj.dev:empire/altair/altair-integration-pdf-generation.git
clone git@gitlab.cj.dev:empire/altair/altair-integration.git
clone git@gitlab.cj.dev:empire/altair/altair-payout-requester.git
clone git@gitlab.cj.dev:empire/altair/altair-revenue-interface-api.git
clone git@gitlab.cj.dev:empire/altair/altair-revenue-interface-processor.git
clone git@gitlab.cj.dev:empire/altair/altair-vendor-id-requester.git
clone git@gitlab.cj.dev:empire/conversions/commission-admin-tool.git
clone git@gitlab.cj.dev:empire/conversions/commission-detail-api
clone git@gitlab.cj.dev:empire/conversions/conversion-publisher.git
clone git@gitlab.cj.dev:empire/conversions/fintech-admin-tool-ui.git
clone git@gitlab.cj.dev:empire/conversions/fintech-admin-tool.git
clone git@gitlab.cj.dev:empire/conversions/order-service-lambdas
clone git@gitlab.cj.dev:empire/financial-service/financial-service
clone git@gitlab.cj.dev:empire/financial-service/financial-service-k8s.git
clone git@gitlab.cj.dev:empire/fx/foreign-exchange-service-protocol.git
clone git@gitlab.cj.dev:empire/fx/foreign-exchange-service.git
clone git@gitlab.cj.dev:empire/grafana.git
clone git@gitlab.cj.dev:empire/k8s/foreign-exchange-service-k8s.git
clone git@gitlab.cj.dev:empire/k8s/payment-fee-mgmt-api-k8s.git
clone git@gitlab.cj.dev:empire/k8s/payment-fee-mgmt-ui-k8s.git
clone git@gitlab.cj.dev:empire/k8s/payment-fee-service-k8s.git
clone git@gitlab.cj.dev:empire/k8s/payment-scheduling-api-k8s.git
clone git@gitlab.cj.dev:empire/k8s/payment-scheduling-service-k8s.git
clone git@gitlab.cj.dev:empire/k8s/payout-action-based-commissions-extract-k8s.git
clone git@gitlab.cj.dev:empire/legacy-financial-service/legacy-financial-service-k8s.git
clone git@gitlab.cj.dev:empire/legacy-financial-service/legacy-financial-service-protocol.git
clone git@gitlab.cj.dev:empire/legacy-financial-service/legacy-financial-service.git
clone git@gitlab.cj.dev:empire/minimum-cj-fee-processor
clone git@gitlab.cj.dev:empire/payments/payment-fee-mgmt-api.git
clone git@gitlab.cj.dev:empire/payments/payment-fee-service.git
clone git@gitlab.cj.dev:empire/payments/payment-scheduling-service.git
clone git@gitlab.cj.dev:empire/payments/protocol.git
clone git@gitlab.cj.dev:empire/payouts/adjustment-processor.git
clone git@gitlab.cj.dev:empire/payouts/create-payouts.git
clone git@gitlab.cj.dev:empire/payouts/financial-service-protocol
clone git@gitlab.cj.dev:empire/payouts/payout
clone git@gitlab.cj.dev:empire/payouts/payout-orchestration.git
clone git@gitlab.cj.dev:empire/payouts/payouts-post-create.git
clone git@gitlab.cj.dev:empire/taxes/publisher-tax-forms-api.git
clone git@gitlab.cj.dev:empire/taxes/publisher-tax-forms-ui.git
clone git@gitlab.cj.dev:empire/taxes/tax-status-extractor.git
clone git@gitlab.cj.dev:empire/tools/nexus-tools.git
clone git@gitlab.cj.dev:empire/tools/partner-payment-demo-data.git
