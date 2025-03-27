#!/bin/bash

set -eu

ARCHS="arm64 armhf"

# common directory variables
SYSCONFDIR="${SYSCONFDIR:-/etc}"
SRC_DIR="$(pwd)"

# Debian package information
PACKAGE_NAME="${PACKAGE_NAME:-framebuffer-vncserver}"
RELEASE_VERSION="${RELEASE_VERSION:-999.999.999}"

# Cross-compiling armv7l for building of package
build_armhf()
{
    local BUILD_DIR="${SRC_DIR}/_build_armhf"
    local ARCH="armhf"
    mkdir -p "${BUILD_DIR}"
    cd "${BUILD_DIR}" || return
    rm -f ./*.deb

    # Create Debian control files
    mkdir -p "${BUILD_DIR}/DEBIAN"
    sed -e 's|@RELEASE_VERSION@|'"${RELEASE_VERSION}"'|g' \
        -e 's|@ARCH@|'"${ARCH}"'|g' \
       "${SRC_DIR}/debian/control.in" > "${BUILD_DIR}/DEBIAN/control"
    cp "${SRC_DIR}/debian/postinst" "${BUILD_DIR}/DEBIAN/"

    echo "Building for armhf with cmake"
    cmake .. -DCMAKE_INSTALL_PREFIX=/usr -DCPACK_PACKAGE_VERSION="${RELEASE_VERSION}" -DCPACK_PACKAGE_NAME="${PACKAGE_NAME}" -DCPACK_PACKAGE_ARCH=armv7l
    create_debian_package
}

# Cross-compiling aarch64 for building of package
build_arm64()
{
    local BUILD_DIR="${SRC_DIR}/_build_arm64"
    local ARCH="arm64"
    mkdir -p "${BUILD_DIR}"
    cd "${BUILD_DIR}" || return
    rm -f ./*.deb

    # Create Debian control files
    mkdir -p "${BUILD_DIR}/DEBIAN"
    sed -e 's|@RELEASE_VERSION@|'"${RELEASE_VERSION}"'|g' \
        -e 's|@ARCH@|'"${ARCH}"'|g' \
       "${SRC_DIR}/debian/control.in" > "${BUILD_DIR}/DEBIAN/control"
    cp "${SRC_DIR}/debian/postinst" "${BUILD_DIR}/DEBIAN/"

    echo "Building for arm64 with cmake"
    cmake .. -DCMAKE_INSTALL_PREFIX=/usr -DCPACK_PACKAGE_VERSION="${RELEASE_VERSION}" -DCPACK_PACKAGE_NAME="${PACKAGE_NAME}" -DCPACK_PACKAGE_ARCH=arm64
    create_debian_package
}

create_debian_package()
{
    make package
}

cleanup()
{
    rm -rf "${SRC_DIR}/_build_armhf"
    rm -rf "${SRC_DIR}/_build_arm64"
}

usage()
{
    echo "Usage: ${0} [OPTIONS]"
    echo "  -c   Explicitly cleanup the build directories"
    echo "  -h   Print this usage"
    echo "NOTE: This script requires root permissions to run."
}

while getopts ":hc" options; do
    case "${options}" in
    c)
        cleanup
        exit 0
        ;;
    h)
        usage
        exit 0
        ;;
    :)
        echo "Option -${OPTARG} requires an argument."
        exit 1
        ;;
    ?)
        echo "Invalid option: -${OPTARG}"
        exit 1
        ;;
    esac
done
shift "$((OPTIND - 1))"

cleanup

# Loop through architectures and build
for ARCH in ${ARCHS}; do
    if [[ "${ARCH}" == "armhf" ]]; then
        build_armhf
    elif [[ "${ARCH}" == "arm64" ]]; then
        build_arm64
    fi
done
