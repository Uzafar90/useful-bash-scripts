```bash
#!/bin/bash

set -e

# Update system packages
update_system() {
    echo "Updating system packages..."
    sudo apt update
    sudo apt upgrade -y
}

# Install required dependencies
install_dependencies() {
    echo "Installing dependencies..."
    sudo apt install -y ca-certificates curl
}

# Add Docker's official GPG key
add_docker_gpg_key() {
    echo "Adding Docker GPG key..."

    sudo install -m 0755 -d /etc/apt/keyrings

    sudo curl -fsSL \
        https://download.docker.com/linux/ubuntu/gpg \
        -o /etc/apt/keyrings/docker.asc

    sudo chmod a+r /etc/apt/keyrings/docker.asc
}

# Add Docker's official APT repository
add_docker_repo() {
    echo "Adding Docker APT repository..."

    sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "\${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

    sudo apt update
}

# Install Docker Engine and plugins
install_docker() {
    echo "Installing Docker Engine..."

    sudo apt install -y \
        docker-ce \
        docker-ce-cli \
        containerd.io \
        docker-buildx-plugin \
        docker-compose-plugin
}

# Enable and start Docker service
start_docker() {
    echo "Enabling and starting Docker..."

    sudo systemctl enable docker
    sudo systemctl start docker
}

# Verify Docker installation
verify_docker() {
    echo "Verifying Docker installation..."

    sudo systemctl status docker --no-pager

    echo ""
    echo "Docker version:"
    sudo docker --version

    echo ""
    echo "Docker Compose version:"
    sudo docker compose version

    echo ""
    echo "Running Docker hello-world test..."

    sudo docker run --rm hello-world

    echo ""
    echo "Docker installation completed successfully!"
}

# Main installation process
main() {
    echo "=================================="
    echo " Starting Docker Installation"
    echo "=================================="

    update_system
    install_dependencies
    add_docker_gpg_key
    add_docker_repo
    install_docker
    start_docker
    verify_docker

    echo "=================================="
    echo " Docker Setup Complete!"
    echo "=================================="
}

main
exit 0
```
