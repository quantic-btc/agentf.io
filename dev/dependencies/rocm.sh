# Check and install dependencies
echo "Checking GPU compatibility and installing ROCm..."
lspci | grep -i amd


# ROCm installation
echo "Installing ROCm components..."

sudo apt update
sudo apt install -y wget
wget https://repo.radeon.com/rocm/apt/debian/rocm.gpg.key
sudo apt-key add rocm.gpg.key
echo 'deb [arch=amd64] https://repo.radeon.com/rocm/apt/6.1 jammy main' | sudo tee /etc/apt/sources.list.d/rocm.list

install_if_needed "rocm-opencl-runtime"
install_if_needed "rocm-hip-runtime"
install_if_needed "rocm-utils"
install_if_needed "rocm-device-libs"


# Configure ROCm environment
echo "Configuring ROCm environment..."
sudo usermod -aG render "$USER"
sudo usermod -aG video "$USER"
newgrp render
newgrp video

# Persist permissions after reboot
sudo udevadm control --reload-rules
sudo udevadm trigger

# Set GFX version for Phoenix3 (RDNA 3)
echo 'export PATH=$PATH:/opt/rocm/bin:/opt/rocm/hip/bin' >> ~/.bashrc
echo 'export HSA_OVERRIDE_GFX_VERSION=11.0.0' >> ~/.bashrc  # Phoenix3/RDNA3
source ~/.bashrc

# Check and load kfd module
echo "Checking kfd module..."
if find /lib/modules/$(uname -r) -name "*kfd*" | grep -q kfd; then
    echo "kfd module found. Loading..."
    sudo modprobe kfd
else
    echo "kfd module not found. Consider installing a compatible kernel (e.g., linux-generic-hwe-24.04)."
    # Uncomment to install HWE kernel (if needed)
    # sudo apt install -y linux-generic-hwe-24.04
fi