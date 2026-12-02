#!/usr/bin/env bash
#
# Merge the product partition into /system/product for targets without a
# product partition (TARGET_OS_BUILD_PRODUCT_PARTITION=false), right before the
# OS images are built. /product becomes a symlink to /system/product, like
# /system_ext.
#
# Resume safe: a resumed build rebuilds decoded APKs into $WORK_DIR/product
# again, so this can run more than once. Files are always copied over, and the
# /system/product config entries are (re)built from, in order:
#   1. $WORK_DIR/configs/{fs_config,file_context}-product (first run only)
#   2. the source firmware product configs
#   3. defaults for paths that are still missing (dir 755, file 644, system_file)
#
# usage: merge_product_into_system.sh <source firmware dir>

set -e

SYS="$WORK_DIR/system"
FC="$WORK_DIR/configs/file_context-system"
FS="$WORK_DIR/configs/fs_config-system"
SRC_FW="$1"

if [ -d "$WORK_DIR/product" ]; then
    echo "- Merging /product into /system/product"
    [ -L "$SYS/system/product" ] && rm -f "$SYS/system/product"
    mkdir -p "$SYS/system/product"
    rsync -a "$WORK_DIR/product/" "$SYS/system/product/"
    rm -rf "$WORK_DIR/product"
fi

[ -d "$SYS/system/product" ] && [ ! -L "$SYS/system/product" ] || exit 0

if [ ! -L "$SYS/product" ]; then
    rm -rf "$SYS/product"
    ln -s "/system/product" "$SYS/product"
fi

# fs_config
TMP="$(mktemp)"
{
    [ -f "$WORK_DIR/configs/fs_config-product" ] && grep -E '^product/' "$WORK_DIR/configs/fs_config-product"
    [ -f "$SRC_FW/fs_config-product" ] && grep -E '^product/' "$SRC_FW/fs_config-product"
} | sed 's|^product/|system/product/|' | awk '!seen[$1]++' > "$TMP" || true
sed -i -E '/^product /d; /^system\/product( |\/)/d' "$FS"
echo "product 0 0 644 capabilities=0x0" >> "$FS"
echo "system/product 0 0 755 capabilities=0x0" >> "$FS"
cat "$TMP" >> "$FS"
while IFS= read -r -d "" REL; do
    P="system/product/$REL"
    grep -q -F "$P " "$TMP" && continue
    if [ -d "$SYS/$P" ] && [ ! -L "$SYS/$P" ]; then
        echo "$P 0 0 755 capabilities=0x0"
    else
        echo "$P 0 0 644 capabilities=0x0"
    fi
done < <(find "$SYS/system/product" -mindepth 1 -printf "%P\0") >> "$FS"
rm -f "$TMP"

# file_context (the /product symlink keeps its root label)
{
    [ -f "$WORK_DIR/configs/file_context-product" ] && grep -E '^/product(\(|/| )' "$WORK_DIR/configs/file_context-product"
    [ -f "$SRC_FW/file_context-product" ] && grep -E '^/product(\(|/| )' "$SRC_FW/file_context-product"
} | sed 's|^/product|/system/product|' | awk '!seen[$1]++' > "$WORK_DIR/configs/.product_fc" || true
sed -i -E '/^\/system\/product(\(|\/| |$)/d' "$FC"
# generic fallback first: for regex entries the last match wins in file_contexts
echo "/system/product(/.*)? u:object_r:system_file:s0" >> "$FC"
cat "$WORK_DIR/configs/.product_fc" >> "$FC"
rm -f "$WORK_DIR/configs/.product_fc"
grep -q -E '^/system/product ' "$FC" || echo "/system/product u:object_r:system_file:s0" >> "$FC"

rm -f "$WORK_DIR/configs/fs_config-product" "$WORK_DIR/configs/file_context-product"

exit 0
