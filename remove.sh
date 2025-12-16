#!/bin/bash

red() {
  printf '\033[31m%s\033[0m\n' "$*"
}

yellow() {
  printf '\033[33m%s\033[0m\n' "$*"
}

green() {
  printf '\033[32m%s\033[0m\n' "$*"
}

prompt() {
  read -r -p $'\033[35m'"$1"$'\033[32m [Y/n] \033[0m' CHOICE
  if [ -z "$CHOICE" ]; then
    echo 1
  else
    case "$CHOICE" in
    y | Y) echo 1 ;;
    n | N) echo 0 ;;
    esac
  fi
}

SRC=$(dirname "$0")
DEST=$HOME
BACKUP_DIR="$HOME/.local/old"

green "Welcome to dotfiles removal!"
green "This script will remove all installed dotfiles and restore backups if available."

if [ ! -d "$BACKUP_DIR" ] && [ ! -d "${BACKUP_DIR}_1" ]; then
  yellow "No backup directory found. The script may not have been installed with the installation script."
  yellow "Proceeding will only remove files that exist."
fi

if [ $(prompt "Are you sure you want to remove all installed dotfiles?") = 0 ]; then
  exit 0
fi

# Find the latest backup directory
OLD_DIR="$HOME/.local/old"
if [ ! -d "$OLD_DIR" ]; then
  i=1
  while :; do
    CANDIDATE="${OLD_DIR}_${i}"
    if [ -d "$CANDIDATE" ]; then
      OLD_DIR="$CANDIDATE"
    else
      if [ $i -gt 1 ]; then
        OLD_DIR="${OLD_DIR}_$((i - 1))"
      fi
      break
    fi
    i=$((i + 1))
  done
fi

# Remove installed .config files
green "Removing .config files..."
if [ -d "$DEST/.config" ]; then
  for CONFIG_PATH in $SRC/.config/*; do
    if [ -d "$CONFIG_PATH" ]; then
      NAME=$(basename "$CONFIG_PATH")

      if [ -d "$DEST/.config/$NAME" ]; then
        rm -rf "$DEST/.config/$NAME"
        green "Removed: $DEST/.config/$NAME"
      fi

      # Restore backup if exists
      if [ -d "$OLD_DIR/.config/$NAME" ]; then
        mv "$OLD_DIR/.config/$NAME" "$DEST/.config/"
        green "Restored: $DEST/.config/$NAME from backup"
      fi
    fi
  done
fi

# Remove installed scripts
green "Removing scripts from .local/bin..."
if [ -d "$DEST/.local/bin" ] && [ -d "$SRC/.local/bin" ]; then
  # Remove files that were installed from source
  for SCRIPT in "$SRC"/.local/bin/*; do
    if [ -f "$SCRIPT" ] || [ -d "$SCRIPT" ]; then
      SCRIPT_NAME=$(basename "$SCRIPT")
      if [ -e "$DEST/.local/bin/$SCRIPT_NAME" ]; then
        rm -rf "$DEST/.local/bin/$SCRIPT_NAME"
        green "Removed: $DEST/.local/bin/$SCRIPT_NAME"
      fi
    fi
  done

  # Restore backup if exists
  if [ -d "$OLD_DIR/.local/bin" ]; then
    mv "$OLD_DIR/.local/bin" "$DEST/.local/"
    green "Restored: $DEST/.local/bin from backup"
  fi
fi

# Remove installed share files
green "Removing .local/share files..."
if [ -d "$DEST/.local/share" ]; then
  for SHARE_PATH in "$SRC"/.local/share/*; do
    if [ -d "$SHARE_PATH" ]; then
      NAME=$(basename "$SHARE_PATH")

      # Skip applications and templates as they might be merged
      if [ "$NAME" = "applications" ] || [ "$NAME" = "templates" ]; then
        continue
      fi

      if [ -d "$DEST/.local/share/$NAME" ]; then
        rm -rf "$DEST/.local/share/$NAME"
        green "Removed: $DEST/.local/share/$NAME"
      fi

      # Restore backup if exists
      if [ -d "$OLD_DIR/.local/share/$NAME" ]; then
        mv "$OLD_DIR/.local/share/$NAME" "$DEST/.local/share/"
        green "Restored: $DEST/.local/share/$NAME from backup"
      fi
    fi
  done
fi

# Remove applications and templates
green "Removing applications and templates..."
if [ -d "$SRC/.local/share/applications" ]; then
  for APP in "$SRC"/.local/share/applications/*; do
    if [ -f "$APP" ]; then
      APP_NAME=$(basename "$APP")
      if [ -f "$DEST/.local/share/applications/$APP_NAME" ]; then
        rm -f "$DEST/.local/share/applications/$APP_NAME"
        green "Removed: $DEST/.local/share/applications/$APP_NAME"
      fi
    fi
  done
fi

if [ -d "$SRC/.local/share/templates" ]; then
  for TEMPLATE in "$SRC"/.local/share/templates/*; do
    if [ -f "$TEMPLATE" ]; then
      TEMPLATE_NAME=$(basename "$TEMPLATE")
      if [ -f "$DEST/.local/share/templates/$TEMPLATE_NAME" ]; then
        rm -f "$DEST/.local/share/templates/$TEMPLATE_NAME"
        green "Removed: $DEST/.local/share/templates/$TEMPLATE_NAME"
      fi
    fi
  done
fi

# Restore applications and templates from backup
if [ -d "$OLD_DIR/.local/share/applications" ]; then
  for APP in "$OLD_DIR"/.local/share/applications/*; do
    if [ -f "$APP" ]; then
      APP_NAME=$(basename "$APP")
      mv "$APP" "$DEST/.local/share/applications/"
      green "Restored: $DEST/.local/share/applications/$APP_NAME from backup"
    fi
  done
fi

if [ -d "$OLD_DIR/.local/share/templates" ]; then
  for TEMPLATE in "$OLD_DIR"/.local/share/templates/*; do
    if [ -f "$TEMPLATE" ]; then
      TEMPLATE_NAME=$(basename "$TEMPLATE")
      mv "$TEMPLATE" "$DEST/.local/share/templates/"
      green "Restored: $DEST/.local/share/templates/$TEMPLATE_NAME from backup"
    fi
  done
fi

# Remove .zshenv
green "Removing .zshenv..."
if [ -f "$DEST/.zshenv" ] && [ -f "$SRC/.zshenv" ]; then
  # Compare to see if it's our installed version
  if cmp -s "$DEST/.zshenv" "$SRC/.zshenv"; then
    rm -f "$DEST/.zshenv"
    green "Removed: $DEST/.zshenv"
  else
    yellow "Skipping: $DEST/.zshenv (modified or not from installation)"
  fi
fi

# Restore .zshenv from backup if exists
if [ -f "$OLD_DIR/.zshenv" ]; then
  mv "$OLD_DIR/.zshenv" "$DEST/"
  green "Restored: $DEST/.zshenv from backup"
fi

# Remove wallpapers
green "Removing wallpapers..."
if [ -d "$DEST/media/pictures/wallpapers" ] && [ -d "$SRC/wallpapers" ]; then
  # Compare structure to see if it's our installation
  if [ -d "$DEST/media/pictures/wallpapers" ]; then
    rm -rf "$DEST/media/pictures/wallpapers"
    green "Removed: $DEST/media/pictures/wallpapers"
  fi
fi

# Reset GTK and icon themes to default
green "Resetting GTK and icon themes to defaults..."
if command -v gsettings &>/dev/null; then
  gsettings reset org.gnome.desktop.interface icon-theme
  gsettings reset org.gnome.desktop.interface gtk-theme
  gsettings reset org.gnome.desktop.wm.preferences theme
  green "GTK and icon themes reset to defaults"
fi

# Clean up empty directories
green "Cleaning up empty directories..."
find "$DEST/.config" -type d -empty -delete 2>/dev/null
find "$DEST/.local" -type d -empty -delete 2>/dev/null
find "$DEST/media" -type d -empty -delete 2>/dev/null

# Remove backup directory if empty
if [ -d "$OLD_DIR" ]; then
  if [ -z "$(ls -A "$OLD_DIR")" ]; then
    rm -rf "$OLD_DIR"
    green "Removed empty backup directory: $OLD_DIR"
  else
    yellow "Backup directory not empty, keeping: $OLD_DIR"
    yellow "You may want to manually check what's inside."
  fi
fi

green "Removal complete!"
green "Note: Some manual cleanup might still be needed for:"
green "  - Spicetify themes (run: spicetify restore)"
green "  - VSCodium extensions (remove manually from editor)"
green "  - Oh My Zsh (remove manually if desired)"
