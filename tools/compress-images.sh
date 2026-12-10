#!/bin/bash
# يصغّر الصور لعرض 800 بكسل ويحوّلها WebP (أو JPEG لو cwebp مو موجود).
# كلها أدوات موجودة على الجهاز — ما يحتاج تنزيل.
# الاستخدام: tools/compress-images.sh <مجلد المصدر> <مجلد الهدف>
set -u
SRC="${1:?مجلد المصدر مطلوب}"
DST="${2:?مجلد الهدف مطلوب}"
MAX_W=800
QUALITY=72

mkdir -p "$DST"
USE_WEBP=0
command -v cwebp >/dev/null 2>&1 && USE_WEBP=1
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

count=0
while IFS= read -r -d '' f; do
    rel="${f#"$SRC"/}"

    if [ "$USE_WEBP" -eq 1 ]; then
        out="$DST/${rel%.*}.webp"
        mkdir -p "$(dirname "$out")"
        # نصغّر أولًا بـ sips (يفهم كل الصيغ) ثم نحوّل WebP
        stage="$TMP/stage.png"
        sips -s format png -Z "$MAX_W" "$f" --out "$stage" >/dev/null 2>&1 || continue
        cwebp -quiet -q "$QUALITY" "$stage" -o "$out" >/dev/null 2>&1 || continue
    else
        out="$DST/${rel%.*}.jpg"
        mkdir -p "$(dirname "$out")"
        sips -s format jpeg -s formatOptions "$QUALITY" -Z "$MAX_W" "$f" --out "$out" >/dev/null 2>&1 || continue
    fi

    count=$((count + 1))
    [ $((count % 100)) -eq 0 ] && echo "ضغطت $count صورة"
done < <(find "$SRC" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) -print0)

echo "خلص — $count صورة ($([ "$USE_WEBP" -eq 1 ] && echo WebP || echo JPEG))"
echo "قبل: $(du -sh "$SRC" | cut -f1)"
echo "بعد: $(du -sh "$DST" | cut -f1)"
