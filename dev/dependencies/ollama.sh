# Install Ollama
echo "Installing Ollama..."
if ! command -v ollama &> /dev/null; then
    curl -fsSL https://ollama.com/install.sh -o install_ollama.sh
    sudo chmod +x install_ollama.sh
    sudo bash ./install_ollama.sh
    sudo systemctl enable --now ollama.service
else
    echo "Ollama is already installed."
fi