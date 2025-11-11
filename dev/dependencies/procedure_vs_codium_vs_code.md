
# Procédure d'Installation de VS Codium et Désinstallation de VS Code

## Contexte
Ce document décrit comment installer **VS Codium** (alternative open-source à VS Code) et désinstaller **VS Code** sur Ubuntu 24.04 LTS / Debian.

---

## 1. Installation de VS Codium

### Objectif
Installer une version open-source et sans télémétrie de VS Code.

### Étapes

1. **Ajouter le dépôt officiel** :
   ```bash
   wget -qO - https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/raw/master/pub.gpg | sudo gpg --dearmor -o /usr/share/keyrings/vscodium-archive-keyring.gpg
   ```

2. **Ajouter la source APT** :
   ```bash
   echo 'deb [ signed-by=/usr/share/keyrings/vscodium-archive-keyring.gpg ] https://paulcarroty.gitlab.io/vscodium-deb-rpm-repo/debs vscodium main' | sudo tee /etc/apt/sources.list.d/vscodium.list
   ```

3. **Mettre à jour et installer** :
   ```bash
   sudo apt update
   sudo apt install codium
   ```

4. **Lancer VS Codium** :
   ```bash
   codium
   ```

5. **(Optionnel) Installer des extensions depuis Open VSX** :
   - Ouvre VS Codium.
   - Va dans **Extensions** (Ctrl+Shift+X).
   - Clique sur l’icône en haut à droite (⚙️) → **Extensions: Configure Extension Registry**. 
   - Ajoute `https://open-vsx.org` comme registry.
   - Installe tes extensions (ex: `Ollama`, `Python`, `GitLens`).

---

## 2. Désinstallation de VS Code

### Objectif
Supprimer complètement VS Code et ses dépendances.

### Étapes

1. **Supprimer VS Code** :
   ```bash
   sudo apt purge code
   ```

2. **Supprimer les fichiers de configuration et données** :
   ```bash
   rm -rf ~/.config/Code
   rm -rf ~/.vscode
   rm -rf /etc/apt/sources.list.d/vscode.list
   ```

3. **(Optionnel) Supprimer la clé GPG de Microsoft** :
   ```bash
   sudo rm /usr/share/keyrings/microsoft-archive-keyring.gpg
   ```

4. **Mettre à jour APT** :
   ```bash
   sudo apt update
   ```

---

## 3. Vérification Post-Installation/Désinstallation

- **Pour VS Codium** :
  ```bash
  codium --version
  ```
  *(Doit afficher la version installée.)*

- **Pour VS Code** :
  ```bash
  which code
  ```
  *(Ne doit rien retourner.)*

---

## 4. Configuration Recommandée pour VS Codium

- **Désactiver toute télémétrie résiduelle** (même si Codium n’en a pas) :
  Ajoute ceci à `settings.json` (Ctrl+, → icône "Open Settings (JSON)") :
  ```json
  {
    "telemetry.enableTelemetry": false,
    "telemetry.enableCrashReporter": false
  }
  ```

- **Activer Remote-SSH** :
  - Installe l’extension **Remote - SSH** depuis Open VSX.
  - Connecte-toi à ton A8 Max :
    ```bash
    codium --remote ssh user@ip-du-a8-max
    ```

---

## 5. Notes Importantes
- **Compatibilité** : VS Codium utilise le même marketplace d’extensions que VS Code (via Open VSX).
- **Mises à jour** : Les mises à jour se font via `sudo apt upgrade`.
- **Backup** : Sauvegarde tes configurations (`~/.config/VSCodium`) avant toute réinstallation.
