#!/bin/bash
# Function to install a package if needed with a snap priority

install_if_needed() {
    if ! command -v "$1" &> /dev/null; then
        echo "$1 is not installed. Attempting to install..."

        # Skip Snap for packages known to be unavailable as Snaps
        case "$1" in
            "git"|"python3-pip"|"libsqlite3-dev"|"openssh-server"|"rocm-hip-runtime"|"rocm-opencl-runtime"|"rocm-utils"|"rocm-device-libs"|"curl")
                echo "Skipping Snap for $1 (not available). Trying with apt..."
                sudo apt update && sudo apt install -y "$1"
                ;;
            *)
                # Try Snap first for other packages
                if sudo snap install "$1"; then
                    echo "$1 installed successfully via snap."
                else
                    echo "Failed to install $1 via snap. Trying with apt..."
                    sudo apt update && sudo apt install -y "$1"
                fi
                ;;
        esac
    else
        echo "$1 is already installed."
    fi
}


# 1. Install basic tools
echo "Installing basic tools..."
install_if_needed "bitwarden"
install_if_needed "git"
install_if_needed "curl"
install_if_needed "wget"
install_if_needed "python3.12"
#install_if_needed "python3-pip"
install_if_needed "libsqlite3-dev"
install_if_needed "openssh-server"

# 2. Install VS Codium (VS Code open-source alternative)
echo "Installing VS Codium..."
if ! command -v codium &> /dev/null; then
    wget -qO - https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/raw/master/pub.gpg | gpg --dearmor | sudo dd of=/usr/share/keyrings/vscodium-archive-keyring.gpg
    echo 'deb [ signed-by=/usr/share/keyrings/vscodium-archive-keyring.gpg ] https://download.vscodium.com/debs vscodium main' | sudo tee /etc/apt/sources.list.d/vscodium.list
    sudo apt update
    install_if_needed "codium"
else
    echo "VS Codium is already installed."
fi

#installing gitea
sudo chmod +x ./gitea.sh
sudo ./gitea.sh

#installing ollama that installs rocm or cuda
sudo chmod +x ./ollama.sh
sudo ./ollama.sh


# Download Mistral model
echo "Downloading Mistral model..."
ollama pull mistral
ollama list

# Install uv and set up Python environment
echo "Installing uv and setting up Python environment..."
export UVPATH=$HOME/.local/bin
if [ ! -f "$UVPATH/uv" ]; then
    curl -LsSf https://astral.sh/uv/install.sh | sh
fi
$UVPATH/uv venv --python 3.12
source .venv/bin/activate
$UVPATH/uv pip install ollama

# Install and configure Git (with Bitwarden script)
#echo "Configuring Git..."
#if [ -f "2_secure_git_connexion_with_bw.sh" ]; then
#    chmod +x 2_secure_git_connexion_with_bw.sh
#    ./2_secure_git_connexion_with_bw.sh
#else
#    echo "Warning: Git configuration script (2_secure_git_connexion_with_bw.sh) not found."
#fi

# Install and configure Jenkins
echo "Installing Jenkins for CI..."
install_if_needed "jenkins"
sudo systemctl enable --now jenkins

echo "Installation and configuration completed for all phases."
echo ""
echo "Gitea is now available at: http://localhost:3000"
echo "Gitea SSH access: ssh -p 2222 git@localhost"
echo "Default admin account: Create one at first login"
echo ""
echo "ROCm environment is configured for your AMD GPU"
echo "Ollama is installed with the Mistral model ready"
echo "VS Codium and other tools are installed"
