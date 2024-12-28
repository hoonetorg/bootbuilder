FROM ubuntu:24.04

# Install dependencies
RUN apt-get update && apt-get install -y \
    curl \
    xorriso \
    grub-efi-amd64 \
    shim-signed \
    syslinux-utils \
    isolinux \
    mtools \
    dosfstools \
    squashfs-tools \
    squashfs-tools-ng \
    e2fsprogs \
    && rm -rf /var/lib/apt/lists/*

# Create working directory
WORKDIR /bootbuilder

# Create the bootable files directory
RUN mkdir -p /bootbuilder/input /bootbuilder/output /bootbuilder/iso /bootbuilder/img 

# Copy the build script into the container
COPY bootbuilder.sh /bootbuilder/

# Set the entrypoint to the build script
ENTRYPOINT ["/bin/bash", "/bootbuilder/bootbuilder.sh"]

