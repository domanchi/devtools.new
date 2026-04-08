#!/usr/bin/env bash
set -euo pipefail

echo "Installing yq..."

if ! command -v yq &>/dev/null; then
    ARCH="$(uname --machine)"
    case "$ARCH" in
        x86_64)  YQ_ARCH="amd64" ;;
        aarch64) YQ_ARCH="arm64" ;;
        armv7l)  YQ_ARCH="arm" ;;
        *)
            echo "Unsupported architecture: $ARCH"
            exit 1
            ;;
    esac

    echo "Fetching latest yq version..."
    YQ_VERSION="$(
        curl --silent --fail \
            "https://api.github.com/repos/mikefarah/yq/releases/latest" \
        | grep --only-matching --perl-regexp '"tag_name": "\K[^"]*'
    )"
    YQ_BINARY="yq_linux_${YQ_ARCH}"
    YQ_URL="https://github.com/mikefarah/yq/releases/download/${YQ_VERSION}/${YQ_BINARY}"

    echo "Downloading yq ${YQ_VERSION} (${YQ_ARCH})..."
    sudo curl --silent --location --output /usr/local/bin/yq "$YQ_URL"
    sudo chmod +x /usr/local/bin/yq
    echo "yq installed successfully!"
fi

echo "yq installation complete!"
