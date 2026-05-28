#!/bin/bash

# Konfigurasi
FILER_URL="http://127.0.0.1:8888"
USER_LIST="users.txt"
USER_JSON_DIR="./users" # Folder tempat file JSON hasil generate tadi

# Cek apakah file list ada
if [ ! -f "$USER_LIST" ]; then
    echo "Error: File $USER_LIST tidak ditemukan!"
    exit 1
fi

echo "--- Memulai Upload User Identity ke SeaweedFS ---"

while read -r username || [ -n "$username" ]; do
    # Abaikan baris kosong
    [ -z "$username" ] && continue

    # Tentukan path file json (misal: ./generated_users/bank.json)
    USER_FILE="$USER_JSON_DIR/${username}.json"

    # Cek apakah file json-nya beneran ada
    if [ -f "$USER_FILE" ]; then
        echo "========================================================="
        echo "Processing User: $username"
        echo "========================================================="

        echo "Uploading Identity: $username ..."

        # Eksekusi CURL sesuai perintah yang kamu tes berhasil
        # -s: silent, -w: print http_code
        response=$(curl -s -o /dev/null -X POST \
            -F "user=@$USER_FILE" \
            "$FILER_URL/etc/iam/identities?name=$username")

    else
        echo "Skip: File $USER_FILE tidak ada di folder $USER_JSON_DIR"
    fi

echo ""

done < "$USER_LIST"

echo "--- Proses Upload User Selesai ---"
