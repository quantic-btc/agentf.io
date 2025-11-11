#!/bin/bash

# Function to install a package if needed
install_if_needed() {
    if ! command -v "$1" &> /dev/null; then
        echo "$1 is not installed. Installing..."
        if [ "$1" = "bw" ]; then
            sudo snap install bw
        elif [ "$1" = "zenity" ]; then
            sudo apt update && sudo apt install -y zenity
        elif [ "$1" = "openssl" ]; then
            sudo apt update && sudo apt install -y openssl
        elif [ "$1" = "jq" ]; then
            sudo apt update && sudo apt install -y jq
        fi
    else
        echo "$1 is already installed."
    fi
}

# Check and install dependencies
install_if_needed "bw" #encrypted wallet
install_if_needed "zenity" #encrypted answers to pop up
install_if_needed "openssl" 
install_if_needed "jq"

# Check if Bitwarden CLI is logged in
if ! bw status | grep -q "\"status\":\"unlocked\""; then
    echo "Bitwarden login required..."
    bw login
    export BW_SESSION=$(bw unlock --raw)
fi

# Prompt for Git information using Zenity
user_name=$(zenity --entry --title="Git Configuration" --text="Enter your Git username:" --width=300)
if [ -z "$user_name" ]; then
    zenity --error --text="Git username cannot be empty."
    exit 1
fi

user_email=$(zenity --entry --title="Git Configuration" --text="Enter your Git email:" --width=300)
if [ -z "$user_email" ]; then
    zenity --error --text="Git email cannot be empty."
    exit 1
fi

# Check if an "agentf.io" entry already exists in Bitwarden
existing_entry=$(bw list items --search="agentf.io" 2>/dev/null)

if [ -n "$existing_entry" ]; then
    # Extract the ID of the existing entry
    entry_id=$(echo "$existing_entry" | jq -r '.[0].id')

    # Retrieve the notes from the existing entry
    existing_notes=$(bw get item "$entry_id" | jq -r '.notes')

    # Extract existing values
    existing_user_name=$(echo "$existing_notes" | grep "Git Username" | cut -d':' -f2 | xargs)
    existing_user_email=$(echo "$existing_notes" | grep "Git Email" | cut -d':' -f2 | xargs)

    # Compare with new values
    if [ "$user_name" = "$existing_user_name" ] && [ "$user_email" = "$existing_user_email" ]; then
        zenity --info --text="Git information already exists in Bitwarden (agentf.io).\nNo changes needed."
        bw lock  # Lock Bitwarden before exiting
        exit 0
    else
        # Ask for confirmation to update
        zenity --question --text="An 'agentf.io' entry already exists in Bitwarden with different information.\nDo you want to update it?" --ok-label="Yes" --cancel-label="No"
        if [ $? -eq 0 ]; then
            # Update the existing entry
            bw edit item "$entry_id" --notes "Git Username: $user_name\nGit Email: $user_email" 2>/dev/null
            if [ $? -eq 0 ]; then
                zenity --info --text="The 'agentf.io' entry has been updated in Bitwarden."
            else
                zenity --error --text="Error updating the entry in Bitwarden."
                bw lock  # Lock Bitwarden before exiting
                exit 1
            fi
        else
            zenity --info --text="No changes made."
            bw lock  # Lock Bitwarden before exiting
            exit 0
        fi
    fi
else
    # Create a new "agentf.io" entry
    bw create item \
      --name="agentf.io" \
      --type="secureNote" \
      --notes="Git Username: $user_name\nGit Email: $user_email" 2>/dev/null

    if [ $? -eq 0 ]; then
        zenity --info --text="Git information has been saved to Bitwarden (agentf.io) successfully!"
    else
        zenity --error --text="Error saving to Bitwarden."
        bw lock  # Lock Bitwarden before exiting
        exit 1
    fi
fi

# Retrieve information from Bitwarden to configure Git
git_config=$(bw get item "agentf.io")

if [ $? -ne 0 ]; then
    zenity --error --text="Unable to retrieve information from Bitwarden."
    bw lock  # Lock Bitwarden before exiting
    exit 1
fi

# Extract information
extracted_user_name=$(echo "$git_config" | jq -r '.notes' | grep "Git Username" | cut -d':' -f2 | xargs)
extracted_user_email=$(echo "$git_config" | jq -r '.notes' | grep "Git Email" | cut -d':' -f2 | xargs)

# Configure Git
git config --global user.name "$extracted_user_name"
git config --global user.email "$extracted_user_email"

# Verify Git configuration
configured_user_name=$(git config --global user.name)
configured_user_email=$(git config --global user.email)

if [ "$configured_user_name" = "$extracted_user_name" ] && [ "$configured_user_email" = "$extracted_user_email" ]; then
    zenity --info --text="Git has been configured successfully!\nUsername: $configured_user_name\nEmail: $configured_user_email"
else
    zenity --error --text="Error configuring Git."
    bw lock  # Lock Bitwarden before exiting
    exit 1
fi

# Lock Bitwarden session at the end
bw lock
echo "Bitwarden session locked."
