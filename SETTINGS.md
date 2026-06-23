# Claude Code Settings Configuration

This document describes the Claude Code settings and configuration used for developing the Github Explorer iOS app.

## Model Configuration

**Model**: Claude Opus 4.6

## Environment Variables

Standard Claude Code environment configuration was used with default settings.

## Permissions Configuration

### Allowed Operations
- ✅ **Bash commands with xcodebuild**: `Bash(*xcodebuild*)`
  - Used for building and testing iOS projects
  - Example: `xcodebuild test -scheme GithubExplorer -destination '...' -derivedDataPath dd`

### Denied Operations (Security)

Claude Code is configured to **deny read access** to sensitive files:

**Credentials & Secrets:**
- `credentials.*`, `credential.*`, `secret.*`, `secrets.*`
- `token.*`, `tokens.*`, `auth.*`, `authentication.*`
- `key.*`, `keys.*`, `access_key*`, `secret_key*`, `private_key*`
- Password files: `*password*`, `*passwd*`, `*.pswd`, `*.pwd`

**Cryptographic Keys:**
- `*.pem`, `*.key`, `*.p12`, `*.pfx`, `*.asc`, `*.gpg`
- `*.cer`, `*.crt`, `*.pub`
- SSH keys: `id_rsa`, `id_dsa`, `id_ecdsa`, `id_ed25519`

**Environment Files:**
- `.env`, `.env.*`, `env.local`, `.env.local`
- `.env.development.local`, `.env.test.local`, `.env.production.local`
- `.envrc`, `*.env`

**Configuration Files:**
- `.settings`, `settings.local.php`, `local_settings.py`
- `*.config`, `config.json`, `secrets.json`, `secrets.yaml`, `secrets.yml`
- `*.properties`, `*.session`, `*.sess`

**Cloud Provider Credentials:**
- `.aws/**`, `aws.json`, `aws_secrets.yml`
- `terraform.tfvars`, `*.tfstate`, `*.tfstate.backup`
- `azure_credentials.json`, `azure_service_principal.json`
- `*kubeconfig*`

**Build Artifacts & Dependencies:**
- Python: `__pycache__/**`, `*.py[cod]`, `*.egg-info/**`, `.Python`, `env/**`, `venv/**`, `ENV/**`, `.venv/**`
- Node.js: `node_modules/**`, `npm-debug.log*`, `yarn-debug.log*`, `yarn-error.log*`, `.npmrc`, `.yarnrc`, `.yarn/**`
- Java: `*.class`, `*.jar`, `*.war`, `*.ear`, `.gradle/**`, `local.properties`
- Ruby: `.bundle/**`, `vendor/bundle/**`, `*.rbc`, `.gemtags`, `.irbrc`, `vendor/**`
- PHP: `phpunit.xml`, `config.php`, `wp-config.php`
- .NET: `*.suo`, `*.user`, `*.userosscache`, `*.sln.docstates`, `*.csproj.user`, `*.vbproj.user`, `appsettings.Development.json`, `secrets.xml`, `*.Publish.xml`

**Signing & Security:**
- `*.keystore`, `*.jks`, `*.signingkey`

**Databases & Backups:**
- `*.db`, `*.sqlite`, `*.sqlite3`
- `*.sql.gz`, `*.dump`, `*.bak`, `*.backup`

**System Files:**
- macOS: `.DS_Store`, `._*`, `.Spotlight-V100`, `.Trashes`
- Windows: `ehthumbs.db`, `Thumbs.db`, `Desktop.ini`

**Shell History:**
- `.bash_history`, `.zsh_history`, `.mysql_history`, `.psql_history`, `.python_history`, `.lesshst`

## Enabled Plugins

### swift-lsp@claude-plugins-official
**Purpose**: Swift Language Server Protocol integration
**Benefits**:
- Code completion and IntelliSense for Swift
- Real-time syntax checking
- Jump to definition
- Symbol search
- Code navigation

**Status**: ✅ Enabled

### warp@claude-code-warp
**Purpose**: Warp terminal integration
**Benefits**:
- Enhanced terminal experience
- Better command output formatting
- Terminal history and search

**Status**: ✅ Enabled

## Security Notes

1. **No Credentials in Repository**: All sensitive files are blocked from read access
2. **Permission Model**: Deny-by-default for sensitive file patterns
3. **Safe File Access**: Only project source code and documentation are accessible

## Usage in Github Explorer Project

### What Claude Code CAN Do:
- ✅ Read and write source code (`.swift`, `.h`, `.m` files)
- ✅ Read and write project files (`.xcodeproj`, `project.yml`, `Info.plist`)
- ✅ Read and write documentation (`.md`, `.txt`)
- ✅ Run xcodebuild commands for building and testing
- ✅ Run git commands for version control
- ✅ Read test files and test results
- ✅ Access project configuration (non-sensitive)

### What Claude Code CANNOT Do:
- ❌ Read `.env` files or environment secrets
- ❌ Read signing certificates or provisioning profiles
- ❌ Read AWS credentials or cloud provider keys
- ❌ Read SSH keys or cryptographic material
- ❌ Read password files or authentication tokens
- ❌ Access sensitive configuration files

---

**This settings configuration ensures secure, efficient AI-assisted iOS development.**
