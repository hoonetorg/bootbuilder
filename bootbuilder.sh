#!/bin/bash
set -e

# Define directories for the ISO structure
BASE_DIR="/bootbuilder"
INPUT_DIR="/bootbuilder/input"

SQUASHFS_DIR="/boobuilder/squashfs"

OUTPUT_DIR="/bootbuilder/output"
OUTPUT_ISO="$OUTPUT_DIR/bootable.iso"

ISO_DIR="/bootbuilder/iso"
EFI_DIR="$ISO_DIR/EFI/BOOT"
ISOLINUX_DIR="$ISO_DIR/isolinux"
GRUB_DIR="$ISO_DIR/boot/grub"

IMG_DIR="/bootbuilder/img"

# FAI Bootable Files URLs
KERNEL_URL="https://static.tuxedocomputers.com/webfai/fai/prod/vmlinuz"
INITRD_URL="https://static.tuxedocomputers.com/webfai/fai/prod/initrd.img"
SQUASHFS_URL="https://static.tuxedocomputers.com/webfai/fai/prod/squashfs.img"
FAI_CONFIG_URL="https://static.tuxedocomputers.com/webfai/fai_config/prod/fai_config.tgz"
BASEFILE_URL="https://webfai.tuxedocomputers.com/webfai-basefiles/UBUNTU_2404_BASE.tar.xz"

SQUASHFS_IMG_IN="$INPUT_DIR/squashfs.img"
SQUASHFS_IMG_OUT="$SQUASHFS_DIR/squashfs.img"
SQUASHFS_IMG_WD="$SQUASHFS_DIR/squashfs"

FAI_CONFIG_TGZ="$INPUT_DIR/fai_config.tgz"
BASEFILE_TGZ="$INPUT_DIR/UBUNTU_2404_BASE.tar.xz"

# Download files if they don't already exist in /bootbuilder/iso
if [ ! -f "$INPUT_DIR/vmlinuz" ]; then
    echo "Downloading kernel..."
    curl -o "$INPUT_DIR/vmlinuz" $KERNEL_URL
fi

if [ ! -f "$INPUT_DIR/initrd.img" ]; then
    echo "Downloading initrd..."
    curl -o "$INPUT_DIR/initrd.img" $INITRD_URL
fi

if [ ! -f "$SQUASHFS_IMG_IN" ]; then
    echo "Downloading SquashFS image..."
    curl -o "$SQUASHFS_IMG_IN" $SQUASHFS_URL
fi

if [ ! -f "$FAI_CONFIG_TGZ" ]; then
    echo "Downloading FAI config..."
    curl -o "$FAI_CONFIG_TGZ" $FAI_CONFIG_URL
fi

if [ ! -f "$BASEFILE_URL" ]; then
    echo "Downloading FAI config..."
    curl -o "$BASEFILE_TGZ" $BASEFILE_URL
fi

# Prepare the bootable ISO structure
mkdir -p $EFI_DIR
mkdir -p $GRUB_DIR
mkdir -p $SQUASHFS_IMG_WD
mkdir -p $ISOLINUX_DIR
mkdir -p $ISO_DIR/LiveOS
#mkdir -p $ISO_DIR/faicfg

# Copy the kernel, initrd, squashfs, and fai_config to appropriate locations
cp $INPUT_DIR/vmlinuz $ISO_DIR/boot/
cp $INPUT_DIR/initrd.img $ISO_DIR/boot/


# 1. Unsquash the Image
echo "Extracting squashfs.img..."
rm -Rf $SQUASHFS_IMG_WD
mkdir -p $SQUASHFS_IMG_WD
time unsquashfs -f -d $SQUASHFS_IMG_WD "$SQUASHFS_IMG_IN"
# single threaded, 5 times slower
#rm -Rf $SQUASHFS_IMG_WD
#time rdsquashfs -u / -p "$SQUASHFS_IMG_WD" "$SQUASHFS_IMG_IN"

# 2. Inject FAI Config into ext3fs.img using debugfs
#echo "Injecting FAI config into ext3fs.img with debugfs..."
#mkdir -p $SQUASHFS_IMG_WD/var/lib/fai/config

# Use debugfs to add files
#debugfs $SQUASHFS_IMG_WD/LiveOS/ext3fs.img <<EOF

mkdir -p /var/lib/fai/config
cd /var/lib/fai/config
tar -xzf $FAI_CONFIG_TGZ

cd $BASE_DIR
for dir in $(find /var/lib/fai/config -type d); do
    debugfs -w $SQUASHFS_IMG_WD/LiveOS/ext3fs.img -R "mkdir $dir"
done
for file in $(find /var/lib/fai/config -type f); do
    debugfs -w $SQUASHFS_IMG_WD/LiveOS/ext3fs.img -R "write $file $file"
done

debugfs -w $SQUASHFS_IMG_WD/LiveOS/ext3fs.img -R "mkdir /var/lib/fai/config/basefiles"
debugfs -w $SQUASHFS_IMG_WD/LiveOS/ext3fs.img -R "write $BASEFILE_TGZ /var/lib/fai/config/basefiles/$(basename $BASEFILE_TGZ)"

debugfs -R "ls -l /var/lib/fai/config" $SQUASHFS_IMG_WD/LiveOS/ext3fs.img


# 3. Rebuild SquashFS Image
echo "Rebuilding squashfs.img..."
[ -f $SQUASHFS_IMG_OUT ] && rm $SQUASHFS_IMG_OUT
#time mksquashfs $SQUASHFS_IMG_WD "$SQUASHFS_IMG_OUT" -comp xz -b 131072 -Xbcj x86 -all-root -nopad
#time mksquashfs $SQUASHFS_IMG_WD "$SQUASHFS_IMG_OUT" -comp xz -b 131072 -all-root -nopad
time mksquashfs $SQUASHFS_IMG_WD "$SQUASHFS_IMG_OUT" -comp xz -b 131072 -no-xattrs

# 2 times slower
#rm $SQUASHFS_IMG_OUT
#time gensquashfs --pack-dir "$SQUASHFS_IMG_WD" -o "$SQUASHFS_IMG_OUT" --compressor xz -b 1M --comp-extra x86 --all-root --no-tail-packing

# 4. Clean Up
echo "Cleaning up..."
#rm -rf $SQUASHFS_IMG_WD

echo "Done! Repacked SquashFS: $SQUASHFS_IMG_OUT"

cp $SQUASHFS_IMG_OUT $ISO_DIR/LiveOS

#cp $FAI_CONFIG_TGZ $ISO_DIR/
#tar -xzf $FAI_CONFIG_TGZ -C $ISO_DIR/faicfg

# Copy the grubx64.efi from the GRUB installation path
cp /usr/lib/grub/x86_64-efi/monolithic/grubx64.efi $EFI_DIR/
cp /usr/lib/shim/shimx64.efi $EFI_DIR/BOOTx64.EFI
cp /usr/lib/ISOLINUX/isolinux.bin $ISOLINUX_DIR/

    #linux /boot/vmlinuz hostname=fai root=live:/squashfs.img FAI_CONFIG_SRC=/fai.config.tar.gz FAI_FLAGS="menu,verbose,createvt" FAI_ACTION="install" boot=live ro rd.live.image rd.neednet ip=dhcp nomodeset i8042.reset i8042.nomux i8042.nopnp i8042.noloop console=tty0 console=ttyS0,115200n8
    #linux /boot/vmlinuz hostname=fai boot=live live-media-path=/ root=/squashfs.img FAI_CONFIG_SRC=/fai.config.tar.gz FAI_FLAGS="menu,verbose,createvt" FAI_ACTION="install" ro rd.live.image rd.neednet ip=dhcp nomodeset i8042.reset i8042.nomux i8042.nopnp i8042.noloop
    #linux /boot/vmlinuz hostname=fai boot=live live-media=LABEL=ISOIMAGE live-media-path=/ root=live:LABEL=ISOIMAGE rootfstype=auto FAI_CONFIG_SRC=/fai.config.tar.gz FAI_FLAGS="menu,verbose,createvt" FAI_ACTION="install" ro rd.live.image rd.neednet ip=dhcp nomodeset i8042.reset i8042.nomux i8042.nopnp i8042.noloop
    #linux /boot/vmlinuz root=live:CDLABEL=ISOIMAGE rd.live.image hostname=fai FAI_CONFIG_SRC=/run/initramfs/live/fai_config.tgz FAI_FLAGS="menu,verbose,createvt" FAI_ACTION="install" ro ip=dhcp nomodeset i8042.reset i8042.nomux i8042.nopnp i8042.noloop

# Create the grub.cfg configuration file
cat > $GRUB_DIR/grub.cfg <<EOF
set default=0
set timeout=5

menuentry "FAI Boot" {
    linux /boot/vmlinuz root=live:CDLABEL=ISOIMAGE rd.live.image rd.neednet ip=dhcp hostname=fai FAI_CONFIG_SRC=file:///var/lib/fai/config FAI_FLAGS="menu,verbose,createvt" FAI_ACTION="install" ro nomodeset i8042.reset i8042.nomux i8042.nopnp i8042.noloop
    initrd /boot/initrd.img
    boot
}
EOF

cp $GRUB_DIR/grub.cfg $EFI_DIR/

dd if=/dev/zero of=$GRUB_DIR/efi.img bs=1M count=10
mkfs.vfat $GRUB_DIR/efi.img
mmd -i $GRUB_DIR/efi.img ::/EFI ::/EFI/BOOT ::/ISOLINUX
mcopy -i $GRUB_DIR/efi.img $EFI_DIR/BOOTx64.EFI ::/EFI/BOOT/
mcopy -i $GRUB_DIR/efi.img $EFI_DIR/grubx64.efi ::/EFI/BOOT/
mcopy -i $GRUB_DIR/efi.img $ISOLINUX_DIR/isolinux.bin ::/ISOLINUX
#mcopy -i $GRUB_DIR/efi.img $ISOLINUX_DIR/fai_config.tgz ::/

ls -alR $ISO_DIR

# Create the ISO image with xorriso
echo "Creating ISO..."
#xorriso -as mkisofs -r -J -o $OUTPUT_ISO $ISO_DIR
#xorriso -as mkisofs \
#  -iso-level 3 \
#  -c boot.catalog \
#  -b boot/grub/efi.img \
#  -no-emul-boot \
#  -boot-load-size 4 \
#  -boot-info-table \
#  -eltorito-alt-boot \
#  -e boot/grub/efi.img \
#  -no-emul-boot \
#  -isohybrid-gpt-basdat \
#  -o $OUTPUT_ISO \
#  $ISO_DIR
#
xorriso -as mkisofs \
	-isohybrid-mbr /usr/lib/ISOLINUX/isohdpfx.bin \
	-c isolinux/boot.cat \
	-b isolinux/isolinux.bin \
	-no-emul-boot \
	-boot-load-size 4 \
	-boot-info-table \
	-eltorito-alt-boot \
	-e boot/grub/efi.img \
	-no-emul-boot \
	-isohybrid-gpt-basdat \
        -o $OUTPUT_ISO \
         $ISO_DIR

# Make the ISO hybrid (USB bootable)
#echo "Making the ISO hybrid..."
#isohybrid $OUTPUT_ISO

# Install GRUB for UEFI boot
#echo "Installing GRUB for UEFI..."
# If the target system is an actual disk or USB, use the following (but it is commented out since we're in a container)
# grub2-install --target=x86_64-efi --efi-directory=$EFI_DIR --bootloader-id=GRUB --recheck

echo "ISO created at $OUTPUT_ISO"

