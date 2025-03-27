FROM --platform=linux/amd64 registry.hub.docker.com/library/debian:buster

LABEL org.opencontainers.image.source https://github.com/Ultimaker/embedded-workflows

# To make sure that any security update done in debian doesn't break our docker builds
# all version pins are postfixed with a wildcard
RUN apt-get update  \
    && apt-get -y install \
        cmake=3.13.4-1* \
        git=1:2.20.1-2* \
        make=4.2.1-1.2* \
        libvncserver-dev \
        g++ \
    && rm -rf /var/lib/apt/lists/*

COPY docker_env/buildenv_check.sh buildenv_check.sh
