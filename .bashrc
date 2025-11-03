# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
[ -z "$PS1" ] && return

# don't put duplicate lines in the history. See bash(1) for more options
# ... or force ignoredups and ignorespace
HISTCONTROL=ignoredups:ignorespace

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "$debian_chroot" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color) color_prompt=yes;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
	# We have color support; assume it's compliant with Ecma-48
	# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
	# a case would tend to support setf rather than setaf.)
	color_prompt=yes
    else
	color_prompt=
    fi
fi

if [ "$color_prompt" = yes ]; then
    PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# some more ls aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if [ -f /etc/bash_completion ] && ! shopt -oq posix; then
    . /etc/bash_completion
fi



PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
PS1='[\u@\h \w $(kube_ps1)]\$ ' #\u -> user @ -> litral @ \h -> host \w -> relative pwd W\ -> working dir
PS1='[$(kube_ps1) \w]\$ '
PS1='[\w $(kube_ps1)]\$ '

# ============================================================================
# CLI Tools Installation and Bash Completion Setup
# ============================================================================

# --- kubectl completion ---
# Enable bash completion for kubectl if installed
if command -v kubectl &> /dev/null; then
  source <(kubectl completion bash)
  echo "[bashrc] kubectl completion enabled."
else
  echo "[bashrc] kubectl not installed, skipping completion."
fi

# --- helm completion ---
# Install helm if not present, then enable bash completion
if command -v helm &> /dev/null; then
  echo "[bashrc] helm is already installed."
  source <(helm completion bash)
  echo "[bashrc] helm completion enabled."
else
  echo "[bashrc] helm not found. Installing helm..."
  sudo apt-get install -y curl gpg apt-transport-https
  curl -fsSL https://packages.buildkite.com/helm-linux/helm-debian/gpgkey | gpg --dearmor | sudo tee /usr/share/keyrings/helm.gpg > /dev/null
  echo "deb [signed-by=/usr/share/keyrings/helm.gpg] https://packages.buildkite.com/helm-linux/helm-debian/any/ any main" | sudo tee /etc/apt/sources.list.d/helm-stable-debian.list
  sudo apt-get update
  sudo apt-get install -y helm
  if command -v helm &> /dev/null; then
    echo "[bashrc] helm installed successfully."
    source <(helm completion bash)
    echo "[bashrc] helm completion enabled."
  else
    echo "[bashrc] helm installation failed."
  fi
fi

# --- cilium completion ---
# Install cilium CLI if not present, then enable bash completion
if command -v cilium &> /dev/null; then
  echo "[bashrc] cilium CLI is already installed."
  source <(cilium completion bash)
  echo "[bashrc] cilium completion enabled."
else
  echo "[bashrc] cilium CLI not found. Installing cilium CLI..."
  CILIUM_CLI_VERSION=$(curl -s https://raw.githubusercontent.com/cilium/cilium-cli/main/stable.txt)
  CLI_ARCH=amd64
  if [ "$(uname -m)" = "aarch64" ]; then CLI_ARCH=arm64; fi
  curl -L --fail --remote-name-all https://github.com/cilium/cilium-cli/releases/download/${CILIUM_CLI_VERSION}/cilium-linux-${CLI_ARCH}.tar.gz{,.sha256sum}
  sha256sum --check cilium-linux-${CLI_ARCH}.tar.gz.sha256sum
  sudo tar xzvfC cilium-linux-${CLI_ARCH}.tar.gz /usr/local/bin
  rm cilium-linux-${CLI_ARCH}.tar.gz{,.sha256sum}
  if command -v cilium &> /dev/null; then
    echo "[bashrc] cilium CLI installed successfully."
    source <(cilium completion bash)
    echo "[bashrc] cilium completion enabled."
  else
    echo "[bashrc] cilium CLI installation failed."
  fi
fi

# --- kubeadm completion ---
# Enable bash completion for kubeadm if installed
if command -v kubeadm &> /dev/null; then
  source <(kubeadm completion bash)
  echo "[bashrc] kubeadm completion enabled."
else
  echo "[bashrc] kubeadm not installed, skipping completion."
fi

# --- velero completion ---
# Install velero CLI if not present (matching cluster version v1.15.0), then enable bash completion
if command -v velero &> /dev/null; then
  echo "[bashrc] velero CLI is already installed."
  source <(velero completion bash)
  echo "[bashrc] velero completion enabled."
else
  echo "[bashrc] velero CLI not found. Installing velero CLI v1.15.0 to match cluster version..."
  VELERO_VERSION="v1.15.0"
  CLI_ARCH=amd64
  if [ "$(uname -m)" = "aarch64" ]; then CLI_ARCH=arm64; fi
  wget -q https://github.com/vmware-tanzu/velero/releases/download/${VELERO_VERSION}/velero-${VELERO_VERSION}-linux-${CLI_ARCH}.tar.gz -O /tmp/velero.tar.gz
  tar -xzf /tmp/velero.tar.gz -C /tmp
  sudo mv /tmp/velero-${VELERO_VERSION}-linux-${CLI_ARCH}/velero /usr/local/bin/
  rm -rf /tmp/velero.tar.gz /tmp/velero-${VELERO_VERSION}-linux-${CLI_ARCH}
  if command -v velero &> /dev/null; then
    echo "[bashrc] velero CLI installed successfully."
    source <(velero completion bash)
    echo "[bashrc] velero completion enabled."
  else
    echo "[bashrc] velero CLI installation failed."
  fi
fi

# --- kube-ps1 ---
# Load kube-ps1 for Kubernetes prompt customization
if [ -f /usr/local/bin/kube-ps1.sh ]; then
  source /usr/local/bin/kube-ps1.sh
  echo "[bashrc] kube-ps1 loaded from /usr/local/bin/kube-ps1.sh"
else
  echo "[bashrc] kube-ps1 not found in /usr/local/bin/, checking ~/.bashrc.d/kube-ps1.sh..."
  if [ -f ~/.bashrc.d/kube-ps1.sh ]; then
    echo "[bashrc] Copying kube-ps1.sh to /usr/local/bin/..."
    sudo cp ~/.bashrc.d/kube-ps1.sh /usr/local/bin/kube-ps1.sh
    if [ -f /usr/local/bin/kube-ps1.sh ]; then
      source /usr/local/bin/kube-ps1.sh
      echo "[bashrc] kube-ps1 copied and loaded successfully."
    else
      echo "[bashrc] Failed to copy kube-ps1.sh to /usr/local/bin/"
    fi
  else
    echo "[bashrc] kube-ps1.sh not found in ~/.bashrc.d/ either, skipping."
  fi
fi

# Conditionally set kubectl alias to kubecolor
if command -v kubectl &> /dev/null; then
  echo "[bashrc] kubectl is installed, checking for kubecolor..."
  if ! command -v kubecolor &> /dev/null; then
    echo "[bashrc] kubecolor not found. Installing kubecolor..."
    sudo apt-get update -qq
    sudo apt-get install -y apt-transport-https wget
    echo "[bashrc] Downloading kubecolor package..."
    wget -q -O /tmp/kubecolor.deb https://kubecolor.github.io/packages/deb/pool/main/k/kubecolor/kubecolor_$(wget -q -O- https://kubecolor.github.io/packages/deb/version)_$(dpkg --print-architecture).deb
    echo "[bashrc] Installing kubecolor package..."
    sudo dpkg -i /tmp/kubecolor.deb
    rm -f /tmp/kubecolor.deb
    echo "[bashrc] kubecolor installed successfully."
  else
    echo "[bashrc] kubecolor is already installed."
  fi
  
  if command -v kubecolor &> /dev/null; then
    alias kubectl=kubecolor
    echo "[bashrc] kubectl alias set to kubecolor."
  fi
else
  echo "[bashrc] kubectl not installed, skipping kubecolor setup."
fi

alias k=kubectl
alias kp='kubectl get pod -o wide'
alias kpw='watch kubectl get pod -o wide'
alias grep='grep --color=always'
complete -F __start_kubectl k
do="--dry-run=client -o yaml"
ns="kubectl config set-context --current --namespace"
export AWS_ENDPOINT_URL=https://rgw-a.s3.kubetes.com
export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"


#`watch` runs commands in a new shell, so it won't have access to functions defined in your current shell.
#To work around this, you can define the function in a script and then use `watch` to call that script.
#kubectl_top_ns "$1"


export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion


# --- mongosh installation and setup ---
# Check if mongosh is installed, if not, install it following official MongoDB documentation
if command -v mongosh &> /dev/null; then
  echo "[bashrc] mongosh is already installed (version: $(mongosh --version | head -n1))."
else
  echo "[bashrc] mongosh not found. Installing mongosh..."
  
  # Import MongoDB public GPG key
  echo "[bashrc] Importing MongoDB public GPG key..."
  wget -qO- https://www.mongodb.org/static/pgp/server-8.0.asc | sudo tee /etc/apt/trusted.gpg.d/server-8.0.asc > /dev/null
  
  # Create the MongoDB list file for Ubuntu
  echo "[bashrc] Creating MongoDB repository list file..."
  echo "deb [ arch=amd64,arm64 ] https://repo.mongodb.org/apt/ubuntu $(lsb_release -cs)/mongodb-org/8.2 multiverse" | sudo tee /etc/apt/sources.list.d/mongodb-org-8.2.list > /dev/null
  
  # Update package database
  echo "[bashrc] Updating package database..."
  sudo apt-get update -qq
  
  # Install mongosh with OpenSSL 3.0 (most modern systems)
  echo "[bashrc] Installing mongodb-mongosh..."
  sudo apt-get install -y mongodb-mongosh-shared-openssl3 || sudo apt-get install -y mongodb-mongosh
  
  if command -v mongosh &> /dev/null; then
    echo "[bashrc] mongosh installed successfully (version: $(mongosh --version | head -n1))."
  else
    echo "[bashrc] mongosh installation failed."
  fi
fi

# Export MONGOSH connection string with dynamically fetched password
if command -v mongosh &> /dev/null; then
  echo "[bashrc] Setting up MONGOSH environment variable..."
  export MONGOSH="mongosh mongodb://root:$(kubectl -n mongodb get secret mongodb-secret -o jsonpath='{.data.mongodb-root-password}' | base64 --decode)@mongodb-0.mr-elamin.com:27017/admin?retryWrites=true&directConnection=true&tls=false"
  echo "[bashrc] MONGOSH connection string configured."
else
  echo "[bashrc] Skipping MONGOSH export (mongosh not installed)."
fi

# --- ceph and rados CLI installation ---
# Check if ceph CLI is installed, if not, install it from standard Ubuntu repository
if command -v ceph &> /dev/null; then
  echo "[bashrc] ceph CLI is already installed (version: $(ceph --version 2>/dev/null | head -n1 || echo 'unknown'))."
else
  echo "[bashrc] ceph CLI not found. Installing ceph-common package..."
  sudo apt-get update -qq
  sudo apt-get install -y ceph-common
  
  if command -v ceph &> /dev/null; then
    echo "[bashrc] ceph CLI installed successfully (version: $(ceph --version 2>/dev/null | head -n1 || echo 'unknown'))."
  else
    echo "[bashrc] ceph CLI installation failed."
  fi
fi

# Check if rados CLI is installed (included in ceph-common package)
if command -v rados &> /dev/null; then
  echo "[bashrc] rados CLI is already installed (version: $(rados --version 2>/dev/null | head -n1 || echo 'unknown'))."
else
  echo "[bashrc] rados CLI not found (should be included with ceph-common)."
  # rados is part of ceph-common, so if ceph-common is installed, rados should be available
  if command -v ceph &> /dev/null; then
    echo "[bashrc] ceph-common is installed but rados not found in PATH."
  fi
fi

export NODE_TLS_REJECT_UNAUTHORIZED=0
export NODE_IS_TEST_LOCAL=true
export ANSIBLE_HOST_KEY_CHECKING=False
