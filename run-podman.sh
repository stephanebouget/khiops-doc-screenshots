#!/bin/sh
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
khiops_root=${KHIOPS_ROOT:-"$script_dir/../khiops-fork-screenshots"}
image_name=khiops-e2e-local
skip_build=0
coclustering_only=0

while [ "$#" -gt 0 ]; do
    case "$1" in
        --skip-build) skip_build=1 ;;
        --coclustering-only) coclustering_only=1 ;;
        -h|--help)
            echo "Usage: sh run-podman.sh [--skip-build] [--coclustering-only]"
            exit 0
            ;;
        *)
            echo "Usage: sh run-podman.sh [--skip-build] [--coclustering-only]" >&2
            exit 2
            ;;
    esac
    shift
done

if [ ! -f "$khiops_root/CMakePresets.json" ]; then
    echo "Khiops source directory not found: $khiops_root (set KHIOPS_ROOT)." >&2
    exit 1
fi
khiops_root=$(CDPATH= cd -- "$khiops_root" && pwd)

if ! command -v podman >/dev/null 2>&1; then
    echo "Podman is required. Install Podman and initialize its machine first." >&2
    exit 1
fi

if ! podman info >/dev/null 2>&1; then
    echo "Podman is not available. On macOS, start its machine with: podman machine start" >&2
    exit 1
fi

set --
if [ "$skip_build" -eq 1 ]; then
    set -- "$@" --skip-build
fi
if [ "$coclustering_only" -eq 1 ]; then
    set -- "$@" --coclustering-only
fi

podman build \
    --tag "$image_name" \
    --file "$script_dir/Containerfile" \
    "$script_dir"

podman run --rm \
    --volume "$khiops_root:/khiops" \
    --volume "$script_dir:/screenshots" \
    --volume khiops-e2e-maven:/root/.m2 \
    --workdir /khiops \
    "$image_name" \
    sh /screenshots/run-in-podman.sh "$@"
