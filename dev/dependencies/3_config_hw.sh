#!/bin/bash

# Installer Ledger Live pour la gestion des crypto-assets
echo "Installation de Ledger Live pour la gestion des crypto-assets..."
echo "deb [trusted=yes] https://download.live.ledger.com/linux/deb/ stable main" | sudo tee /etc/apt/sources.list.d/ledger-live.list
sudo apt update
sudo apt install -y ledger-live

# Installer Sphincs Bêta
echo "Installation de Sphincs Bêta..."
sudo apt install -y libsodium-dev
git clone https://github.com/sphincs/sphincs-beta.git
cd sphincs-beta
make
sudo make install

echo "Installation et configuration terminées pour les phases 6 à 7."
