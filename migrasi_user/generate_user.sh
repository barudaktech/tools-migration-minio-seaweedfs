#!/bin/bash

USER_DB="generate_user.txt"
OUTPUT_DIR="./users"

# ==============================================================================
# CONFIGURATION: Ubah ke 'false' jika siap untuk men-generate file secara asli
# ==============================================================================
DRY_RUN=false
# ==============================================================================

# Pastikan jq sudah terinstall
if ! command -v jq &> /dev/null; then
    echo "Error: 'jq' belum terinstall. Silakan install terlebih dahulu."
    exit 1
fi

# Tampilkan status mode running
if [ "$DRY_RUN" = true ]; then
    echo "========================================================"
    echo "RUNNING IN DRY-RUN MODE (Tidak ada file yang dibuat)"
    echo "========================================================"
else
    echo "========================================================"
    echo "RUNNING IN PRODUCTION MODE (Membuat file JSON asli)"
    echo "========================================================"
    mkdir -p "$OUTPUT_DIR"
fi

while IFS=: read -r u ak sk b pol
do
    # Lewati baris kosong atau komentar
    [[ -z "$u" || "$u" =~ ^# ]] && continue

    echo "----------------------------------"
    echo "Processing user: $u"
    echo "----------------------------------"

    # 1. Ubah string bucket ke array JSON dengan prefix "Admin:"
    actions_json=$(echo "$b" | jq -R 'split(",") | map("Admin:" + .)')

    # 2. Ubah string policy ke array JSON
    policies_json=$(echo "$pol" | jq -R 'split(",")')

    # 3. Susun full JSON menggunakan jq
    json_result=$(jq -n \
      --arg name "$u" \
      --arg ak "$ak" \
      --arg sk "$sk" \
      --argjson actions "$actions_json" \
      --argjson policies "$policies_json" \
      '{
        "name": $name,
        "credentials": [
          {
            "access_key": $ak,
            "secret_key": $sk
          }
        ],
        "actions": $actions,
        "policy_names": $policies
      }')

    # 4. Kondisi Dry-Run vs Real Execution
    if [ "$DRY_RUN" = true ]; then
        echo -e "$json_result\n"
    else
        echo "$json_result" > "$OUTPUT_DIR/$u.json"
        echo -e "✅ File saved: $OUTPUT_DIR/$u.json\n"
    fi

done < "$USER_DB"

echo "------------ Selesai! ------------"
