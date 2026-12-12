```bash
#!/bin/bash

set -e

# Update system packages
update_system() {
    echo "[1/7] Updating system packages..."
    sudo apt-get update
    sudo apt-get upgrade -y
}

# Install required dependencies
install_dependencies() {
    echo "[2/7] Installing dependencies..."
    sudo apt-get install -y ca-certificates curl
}

# Add Docker's official GPG key
add_docker_gpg_key() {
    echo "[3/7] Adding Docker GPG key..."

    sudo install -m 0755 -d /etc/apt/keyrings

    sudo curl -fsSL \
        https://download.docker.com/linux/ubuntu/gpg \
        -o /etc/apt/keyrings/docker.asc

    sudo chmod a+r /etc/apt/keyrings/docker.asc
}

# Add Docker's official APT repository
add_docker_repo() {
    echo "[4/7] Adding Docker APT repository..."

    . /etc/os-release

    DOCKER_CODENAME="${UBUNTU_CODENAME:-$VERSION_CODENAME}"
    DOCKER_ARCH=$(dpkg --print-architecture)

    if [[ -z "$DOCKER_CODENAME" ]]; then
        echo "Error: Unable to determine Ubuntu codename."
        exit 1
    fi

    sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${DOCKER_CODENAME}
Components: stable
Architectures: ${DOCKER_ARCH}
Signed-By: /etc/apt/keyrings/docker.asc
EOF

    sudo apt-get update
}

# Install Docker Engine and plugins
install_docker() {
    echo "[5/7] Installing Docker Engine..."

    sudo apt-get install -y \
        docker-ce \
        docker-ce-cli \
        containerd.io \
        docker-buildx-plugin \
        docker-compose-plugin
}

# Enable and start Docker service
start_docker() {
    echo "[6/7] Enabling and starting Docker service..."

    sudo systemctl enable docker
    sudo systemctl start docker
}

# Verify Docker installation
verify_docker() {
    echo "[7/7] Verifying Docker installation..."

    if ! sudo systemctl is-active --quiet docker; then
        echo "Error: Docker service is not running."
        sudo systemctl status docker --no-pager
        exit 1
    fi

    echo ""
    echo "Docker Engine:"
    sudo docker --version

    echo ""
    echo "Docker Compose:"
    sudo docker compose version

    echo ""
    echo "Running Docker hello-world test..."

    sudo docker run --rm hello-world

    echo ""
    echo "======================================"
    echo " Docker installed successfully!"
    echo "======================================"
}

# Main installation process
main() {
    echo "======================================"
    echo " Starting Docker Installation"
    echo "======================================"

    update_system
    install_dependencies
    add_docker_gpg_key
    add_docker_repo
    install_docker
    start_docker
    verify_docker
}

main
exit 0
```
