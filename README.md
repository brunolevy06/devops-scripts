# devops-scripts
# DevOps Scripts

A collection of production-ready automation scripts for infrastructure deployment and management.

## 🎯 Purpose

These scripts enforce safety, consistency, and best practices in infrastructure deployments.

## 🛠️ Scripts Included

### 1. Terraform Deployment Script (`deploy.sh`)

Safe, auditable Terraform deployment wrapper with multiple safety checks.

**Features:**
- ✅ Validates AWS credentials before execution
- ✅ Checks for uncommitted Git changes
- ✅ Runs `terraform fmt` and `terraform validate`
- ✅ Generates execution plan for review
- ✅ Requires manual confirmation before apply
- ✅ Comprehensive error handling with line number reporting
- ✅ Timestamped logging for audit trails
- ✅ Dependency checking (Terraform, AWS CLI, Git)

**Usage:**
```bash
# Make script executable
chmod +x deploy.sh

# Run deployment
./deploy.sh
```

**What It Does:**
```
1. Checks if Terraform, AWS CLI, and Git are installed
2. Validates AWS credentials are configured and working
3. Ensures Git working tree is clean (no uncommitted changes)
4. Formats Terraform code with terraform fmt
5. Validates Terraform configuration
6. Generates and displays execution plan
7. Prompts for confirmation
8. Applies changes if confirmed
9. Logs all actions with timestamps to deploy.log
```

**Safety Features:**

The script uses robust error handling:
```bash
set -eo pipefail  # Exit on error, pipe failures
trap 'log "ERROR: Script failed on line $LINENO"' ERR
```

This ensures:
- Script stops immediately if any command fails
- Error location is logged for debugging
- No partial deployments leave infrastructure in inconsistent state

**Example Output:**
```
[2025-01-10 09:15:23] ==== Terraform deployment started ====
[2025-01-10 09:15:23] Checking dependencies...
[2025-01-10 09:15:24] Validating AWS credentials...
[2025-01-10 09:15:25] AWS credentials are valid
[2025-01-10 09:15:25] Checking git working tree...
[2025-01-10 09:15:25] Git working tree is clean
[2025-01-10 09:15:25] Running terraform fmt
[2025-01-10 09:15:26] Running terraform plan
[2025-01-10 09:15:35] Running terraform plan

Do you want to apply this plan? (yes/no): yes
[2025-01-10 09:15:40] User confirmed apply
[2025-01-10 09:15:40] Applying terraform plan
[2025-01-10 09:16:15] ==== Terraform deployment finished ====
```

## 📋 Requirements

### For Terraform Deployment Script:
- Bash 4.0+
- Terraform (any recent version)
- AWS CLI configured with credentials
- Git (for working tree checks)

## 🚀 Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/devops-scripts.git
cd devops-scripts
```

2. Make scripts executable:
```bash
chmod +x *.sh
```

3. (Optional) Add to PATH for easy access:
```bash
# Add to ~/.bashrc or ~/.zshrc
export PATH="$PATH:/path/to/devops-scripts"
```

## 🔧 Configuration

### Environment Variables

Scripts respect standard AWS environment variables:
```bash
export AWS_PROFILE=production
export AWS_REGION=us-east-1
export AWS_DEFAULT_REGION=us-east-1
```

### Customization

You can customize the deployment script by modifying these variables at the top of `deploy.sh`:
```bash
LOG_FILE="deploy.log"  # Change log file location
```

## 📚 Best Practices Implemented

### 1. **Error Handling**
```bash
set -eo pipefail
trap 'log "ERROR: Script failed on line $LINENO"; exit 1' ERR
```
- Exits on any error
- Reports exact line where failure occurred
- Prevents partial/dangerous deployments

### 2. **Dependency Checking**
Validates all required tools are installed before running:
```bash
command -v terraform >/dev/null || { log "Terraform not installed"; exit 1; }
```

### 3. **Git Integration**
Prevents deploying uncommitted changes:
```bash
if ! git diff --quiet || ! git diff --cached --quiet; then
  log "Uncommitted changes detected. Commit or stash first."
  exit 1
fi
```

**Why this matters:**
- Ensures infrastructure code is version controlled
- Prevents "works on my machine" issues
- Maintains deployment auditability

### 4. **Audit Logging**
All actions logged with timestamps:
```bash
log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}
```

### 5. **Human Approval Gates**
Critical operations require explicit confirmation:
```bash
read -rp "Do you want to apply this plan? (yes/no): " choice
```

## 🎓 Learning Resources

These scripts follow industry best practices from:
- [Google's Shell Style Guide](https://google.github.io/styleguide/shellguide.html)
- [Terraform Best Practices](https://www.terraform-best-practices.com/)

## 🔒 Security Considerations

### What These Scripts Do:
✅ Validate credentials before making changes
✅ Log all actions for audit trails
✅ Require explicit approval for destructive operations
✅ Check for uncommitted changes

### What These Scripts DON'T Do:
❌ Store credentials (use AWS credential chain)
❌ Execute unvalidated code
❌ Make changes without user confirmation


## 📝 Usage Examples

### Basic Deployment
```bash
# Deploy infrastructure changes
./deploy.sh
```
## ⚠️ Important Notes

### Before Using in Production:
1. **Test in development environment first**
2. **Review the plan output carefully**
3. **Ensure you have backups** (Terraform state, database snapshots, etc.)
4. **Have a rollback plan ready**

### Not Suitable For:
- ❌ Fully automated CI/CD (requires human confirmation)
- ❌ Multi-region deployments (single region at a time)
- ❌ Complex approval workflows 

**These scripts are designed for interactive, human-supervised deployments.**

## 📊 Logging

All deployments are logged to `deploy.log`:
```bash
# View recent deployments
tail -50 deploy.log

# Search for specific deployment
grep "2025-01-10" deploy.log

# Check for errors
grep ERROR deploy.log
```

## 📝 License

MIT License - feel free to use these scripts in your own infrastructure.

## 👤 Author

**Bruno Levy**

## 🙏 Acknowledgments

Built with inspiration from:
- HashiCorp's Terraform workflow recommendations
- AWS best practices for infrastructure automation
- Real-world production deployment requirements

