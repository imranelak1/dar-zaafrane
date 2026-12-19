#!/usr/bin/env bash
# Ce script crée son propre cluster de validation sur le runner GitHub.
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${RUNNER_TEMP:?}" "${APP_IMAGE:?}"
[[ "${GITHUB_ACTIONS:-}" == true ]] || exit 2
export KUBECONFIG="$PWD/.staging/kubeconfig"
export CHECKPOINT_DISABLE=1
tools="$RUNNER_TEMP/ci-tools"
mkdir -p "$tools"
export PATH="$tools:$PATH"
(
  cd "$tools"
  curl -fsSL --retry 3 https://releases.hashicorp.com/terraform/1.12.2/terraform_1.12.2_linux_amd64.zip -o terraform.zip
  echo '1eaed12ca41fcfe094da3d76a7e9aa0639ad3409c43be0103ee9f5a1ff4b7437  terraform.zip' | sha256sum -c -
  unzip -qo terraform.zip terraform
  curl -fsSL --retry 3 https://github.com/kubernetes-sigs/kind/releases/download/v0.30.0/kind-linux-amd64 -o kind
  echo '517ab7fc89ddeed5fa65abf71530d90648d9638ef0c4cde22c2c11f8097b8889  kind' | sha256sum -c -
  chmod +x kind
)
# Le runner est dédié à ce job et ne conserve pas le laboratoire.
owned_cluster() {
  if [[ -f .staging/node && "$(cat .staging/node)" == "$(docker inspect --type container -f '{{.Id}}' dar-lab-control-plane)" ]]; then
    kind delete cluster --name dar-lab
  fi
}
[[ ! -e .staging ]] || exit 2
trap owned_cluster EXIT
./deploy/staging-local.sh

# Créer une seconde révision sans changer de binaire et exercer le retour arrière.
k() { kubectl -n dar-zaafrane-staging "$@"; }
revision=$(k get deployment app -o 'jsonpath={.metadata.annotations.deployment\.kubernetes\.io/revision}')
k rollout restart deployment/app
k rollout status deployment/app --timeout=270s
./deploy/rollback.sh "$revision"
