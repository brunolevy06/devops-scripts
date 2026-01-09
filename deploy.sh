#!/usr/bin/env bash

# Exit on:
# - error (-e)
# - undefined variable (-u)
# - pipeline error (-o pipefail)
set -eo pipefail


# Global variables
LOG_FILE="deploy.log"

# Logging
log() {
    local message=$1
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $message" | tee -a "$LOG_FILE"
}

# Error handler
trap 'log "ERROR: Script failed on line $LINENO"; exit 1' ERR

check_dependencies() {
  log "Checking dependencies..."
  command -v terraform >/dev/null || { log "Terraform not installed"; exit 1; }
  command -v aws >/dev/null || { log "AWS CLI not installed"; exit 1; }
  command -v git >/dev/null || { log "Git not installed"; exit 1; }
}

check_terraform_version() {
  local required_version="1.5.0"
  local current_version=$(terraform version -json | jq -r '.terraform_version')

  if [ "$(printf '%s\n' "$required_version" "$current_version" | sort -V | head -n1)" != "$required_version" ]; then
    log "ERROR: Terraform $required_version or higher required (found $current_version)"
    exit 1
  fi
}

# Check aws credentials
check_aws_credentials() {
  log "Validating AWS credentials..."
  aws sts get-caller-identity >/dev/null
  log "AWS credentials are valid"
}

# Check if there is something uncommitted
check_git_clean() {
  log "Checking git working tree..."
  if ! git diff --quiet || ! git diff --cached --quiet; then
    log "Uncommitted changes detected. Commit or stash first."
    exit 1
  fi
  log "Git working tree is clean"
}

# Terraform steps

terraform_format() {
  log "Running terraform fmt"
  terraform fmt -recursive
}

terraform_validate(){
  log "Running terraform validate"
  terraform validate
}

terraform_plan(){
  log "Running terraform plan"
  terraform plan -out=tfplan
}

terraform_apply() {
  log "Applying terraform plan"
  terraform apply tfplan
}

# Check the plan output before apply
confirm_apply(){
  echo
  read -rp "Do you want to apply this plan? (yes/no): " choice
  case $choice in
    yes) log "User confirmed apply";;
    *) log "Apply cancelled by user"; exit 0;;
  esac
}

main() {
  log "==== Terraform deployment started ===="
  check_dependencies
  check_terraform_version
  check_aws_credentials
  check_git_clean
  terraform_format
  terraform_plan
  confirm_apply
  terraform_apply

  log "==== Terraform deployment finished ===="
}

main
