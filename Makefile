# Name of the Container image
IMAGE_NAME = bootbuilder

# Path to the bootable files directory (local directory for files)
INPUT_DIR = ./input

# Directory to save the generated ISO/hybrid image
OUTPUT_DIR = ./output

# Path to the output ISO file
OUTPUT_ISO = $(OUTPUT_DIR)/bootable.iso

# Build the Container image
build:
	podman build -t $(IMAGE_NAME) .

# Run the Container container to create the bootable ISO
run:
	mkdir -p ${INPUT_DIR} $(OUTPUT_DIR)
	podman run --rm -v $(INPUT_DIR):/bootbuilder/input:Z -v $(OUTPUT_DIR):/bootbuilder/output:Z $(IMAGE_NAME)

runinter:
	mkdir -p ${INPUT_DIR} $(OUTPUT_DIR)
	podman run -it --rm -v $(INPUT_DIR):/bootbuilder/input:Z -v $(OUTPUT_DIR):/bootbuilder/output:Z --entrypoint /bin/bash $(IMAGE_NAME)

# Clean up any previous ISO image (if it exists)
clean:
	@echo "Cleaning up previous ISO files..."
	rm -f $(OUTPUT_ISO)
	@echo "Cleanup complete."

