#!/bin/bash

set -e

echo "Starting installation of development tools..."

# Update package lists only when needed
APT_UPDATED=false

update_packages() {
    if [ "$APT_UPDATED" = false ]; then
        sudo apt-get update
        APT_UPDATED=true
    fi
}

# Check and install Docker
if command -v docker &> /dev/null; then
    echo "Docker is already installed."
else
    echo "Installing Docker..."
    update_packages
    sudo apt-get install -y docker.io
fi

# Check and install Docker Compose
if docker compose version &> /dev/null || docker-compose version &> /dev/null; then
    echo "Docker Compose is already installed."
else
    echo "Installing Docker Compose..."
    update_packages

    if apt-cache show docker-compose-v2 &> /dev/null; then
        sudo apt-get install -y docker-compose-v2
    else
        sudo apt-get install -y docker-compose
    fi
fi

# Check and install Python 3.9 or newer
if python3 -c 'import sys; sys.exit(sys.version_info < (3, 9))' &> /dev/null; then
    echo "Python 3.9 or newer is already installed."
else
    echo "Installing Python..."
    update_packages
    sudo apt-get install -y python3

    if ! python3 -c 'import sys; sys.exit(sys.version_info < (3, 9))'; then
        echo "Error: Python 3.9 or newer is required."
        exit 1
    fi
fi

# Check and install pip
if python3 -m pip --version &> /dev/null; then
    echo "pip is already installed."
else
    echo "Installing pip..."
    update_packages
    sudo apt-get install -y python3-pip
fi

# Check and install Django
VENV_DIR="$HOME/.venvs/goit-devops"

if python3 -m django --version &> /dev/null; then
    echo "Django is already installed."
    DJANGO_PYTHON="python3"
else
    DJANGO_PYTHON="$VENV_DIR/bin/python"

    if "$DJANGO_PYTHON" -m django --version &> /dev/null; then
        echo "Django is already installed in the virtual environment."
    else
        echo "Preparing Python virtual environment..."
        update_packages
        sudo apt-get install -y python3-venv

        if [ ! -x "$DJANGO_PYTHON" ]; then
            python3 -m venv "$VENV_DIR"
        fi

        echo "Installing Django..."
        "$DJANGO_PYTHON" -m pip install Django
    fi
fi

# Verify installed tools
echo ""
echo "========================================"
echo "Installed versions"
echo "========================================"

docker --version

if docker compose version &> /dev/null; then
    docker compose version
else
    docker-compose --version
fi

python3 --version
python3 -m pip --version
echo "Django: $("$DJANGO_PYTHON" -m django --version)"

echo "========================================"
echo "Installation completed successfully!"
