FROM ubuntu:24.04

RUN apt-get update --quiet \
    && apt-get install --yes \
        bash \
        curl \
        git \
        gpg \
        software-properties-common \
        sudo \
        whiptail \
    && rm --recursive --force /var/lib/apt/lists/*

# Create a non-root user with passwordless sudo for testing install scripts
# that require elevated privileges (e.g. apt-get installs).
RUN useradd --create-home --shell /bin/bash devtools \
    && echo 'devtools ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/devtools \
    && chmod 0440 /etc/sudoers.d/devtools

USER devtools
WORKDIR /home/devtools/devtools
