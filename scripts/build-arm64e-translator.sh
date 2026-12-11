#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
revision=fdf962b83277981e396fad572423a623714017f6
output="$ROOT/build/a64x"
checkout=${1:-"$output/upstream"}

if [[ $# -gt 1 ]]; then
    echo 'Usage: build-arm64e-translator.sh [ios-on-switch-lmao checkout]' >&2
    exit 2
fi
mkdir -p "$output"
if [[ $# -eq 0 ]] && ! git -C "$checkout" cat-file -e "$revision^{commit}" 2>/dev/null; then
    git init --quiet "$checkout"
    git -C "$checkout" fetch --depth=1 https://github.com/brunostjohn/ios-on-switch-lmao.git "$revision"
fi

temp=$(mktemp -d "$output/.compile.XXXXXX")
trap 'rm -rf -- "$temp"' EXIT
package=translate/arm64e
git -C "$checkout" archive "$revision" "$package/a64x" "$package/macho" "$package/tools" |
    tar -x -C "$temp"
source_dir="$temp/$package"
clang -std=c11 -D_DEFAULT_SOURCE -D_DARWIN_C_SOURCE -D_FILE_OFFSET_BITS=64 -O2 \
    -I"$source_dir/a64x" -I"$source_dir/macho" \
    "$source_dir"/a64x/*.c "$source_dir"/macho/*.c "$source_dir"/tools/*.c \
    -o "$temp/arm64e"
mv "$temp/arm64e" "$output/arm64e"
printf '%s\n' "$output/arm64e"
