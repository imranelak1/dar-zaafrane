#!/usr/bin/env bash
# Ce script crée son propre cluster de validation sur le runner GitHub.
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${RUNNER_TEMP:?}" "${APP_IMAGE:?}"
[[ "${GITHUB_ACTIONS:-}" == true ]] || exit 2
export KUBECONFIG="$RUNNER_TEMP/kind-config"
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
terraform -chdir=infra fmt -check -recursive
terraform -chdir=infra init -input=false -lockfile=readonly
terraform -chdir=infra validate
./deploy/test-render.sh
trap 'kind delete cluster --name dar-ci' EXIT
kind create cluster --name dar-ci --wait 150s
kind load docker-image "$APP_IMAGE" --name dar-ci
terraform -chdir=infra apply -input=false -auto-approve -var="kubeconfig=$KUBECONFIG"
terraform -chdir=infra plan -input=false -detailed-exitcode -var="kubeconfig=$KUBECONFIG"
export POSTGRES_PASSWORD JWT_SECRET DAR_DEMO=true
POSTGRES_PASSWORD=$(openssl rand -hex 24)
JWT_SECRET=$(openssl rand -hex 32)
if ! ./deploy/deploy.sh "$APP_IMAGE"; then
  kubectl -n dar-zaafrane-staging get pod,pvc,svc
  kubectl -n dar-zaafrane-staging get events --sort-by=.lastTimestamp | tail -25
  exit 1
fi
kubectl -n dar-zaafrane-staging get pods,svc,pvc
