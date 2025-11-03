# My Bash Configuration

This repository contains my personal `.bashrc` configuration and related scripts for Kubernetes and DevOps workflows.

## Contents

- **`.bashrc`** - Main bash configuration file with automated CLI tool installation and completions
- **`.bashrc.d/`** - Additional bash configuration scripts and utilities
  - `kube-ps1.sh` - Kubernetes prompt customization
  - `kubectl_top_ns` - Kubernetes namespace resource monitoring script

## Features

### Automated CLI Tool Installation
The `.bashrc` automatically checks for and installs the following tools if missing:

- **kubectl** - Kubernetes command-line tool (with bash completion)
- **helm** - Kubernetes package manager (with bash completion)
- **cilium** - Cilium CLI for networking (with bash completion)
- **kubeadm** - Kubernetes cluster bootstrapping (with bash completion)
- **velero** - Kubernetes backup and restore tool (with bash completion)
- **kubecolor** - Colorized kubectl output
- **mongosh** - MongoDB Shell
- **ceph** - Ceph CLI for distributed storage
- **rados** - RADOS CLI for Ceph object storage

### Kubernetes Enhancements

- **kube-ps1** integration for displaying current Kubernetes context in the prompt
- **kubecolor** alias for colorized kubectl output
- Useful aliases:
  - `k` → `kubectl`
  - `kp` → `kubectl get pod -o wide`
  - `kpw` → `watch kubectl get pod -o wide`
  - `do` → `--dry-run=client -o yaml`
  - `ns` → `kubectl config set-context --current --namespace`

### Secure Credentials

- MongoDB connection string with dynamically fetched password from Kubernetes secrets (no hardcoded credentials)
- Passwords and sensitive data excluded from version control

## Installation

1. Clone this repository:
   ```bash
   git clone git@github.com:mr-elamin/my-bashrc.git ~/my-bashrc-github
   ```

2. Backup your existing `.bashrc`:
   ```bash
   cp ~/.bashrc ~/.bashrc.backup
   ```

3. Copy or symlink the configuration:
   ```bash
   cp ~/my-bashrc-github/.bashrc ~/.bashrc
   cp -r ~/my-bashrc-github/.bashrc.d ~/.bashrc.d
   ```

4. Reload your bash configuration:
   ```bash
   source ~/.bashrc
   ```

## Requirements

- Ubuntu 18.04+ (or compatible Debian-based system)
- `sudo` access for installing packages
- Kubernetes cluster access (for Kubernetes-related features)
- SSH key configured for GitHub (if cloning via SSH)

## Customization

The `.bashrc` includes extensive logging with `[bashrc]` prefix to track installation and configuration steps. You can customize:

- Tool versions (e.g., Velero version)
- Installation behavior (comment out tools you don't need)
- Aliases and shortcuts
- Prompt customization

## Security Notes

- The `.bashrc.d/etc/` directory is excluded from version control as it may contain sensitive configuration
- MongoDB passwords are fetched dynamically from Kubernetes secrets, not hardcoded
- Private SSH keys should have `600` permissions

## Contributing

This is a personal configuration repository, but feel free to fork and adapt it to your needs.

## License

MIT License - Feel free to use and modify as needed.

## Author

**mr-elamin**  
GitHub: [@mr-elamin](https://github.com/mr-elamin)
