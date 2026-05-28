#!/bin/bash

# Konfigurasi Alias (Pastikan sudah dikonfigurasi via ./mc alias set)
SOURCE="MINIO"
TARGET="SEAWEEDFS_PROD"
BUCKET_LIST="bucket.txt"

# Cek apakah file list bucket ada
if [ ! -f "$BUCKET_LIST" ]; then
    echo "Error: File $BUCKET_LIST tidak ditemukan!"
    exit 1
fi

echo "--- Memulai Migrasi Bucket dari $SOURCE ke $TARGET ---"

# Loop baca file bucket.txt
while read -r bucket_name || [ -n "$bucket_name" ]; do
    # Abaikan baris kosong
    [ -z "$bucket_name" ] && continue

    echo "========================================================="
    echo "Processing Bucket: $bucket_name"
    echo "========================================================="

    # 1. Create Bucket di SeaweedFS (mb = Make Bucket)
    # Kita tambah flag --ignore-existing supaya tidak error kalau bucket sudah ada
    echo "[1/2] Membuat bucket di SeaweedFS..."
    ./mc mb "$TARGET/$bucket_name" --ignore-existing

    # 2. Mirror data dari MinIO ke SeaweedFS
    # --overwrite: Timpa jika file berbeda
    # --remove: (Opsional) Hapus file di target jika di source sudah tidak ada
    echo "[2/3] Sinkronisasi data (Mirroring)..."
    ./mc mirror --overwrite "$SOURCE/$bucket_name" "$TARGET/$bucket_name"

    # 3. Verify data size bucket and quantity objects
    echo "[3/3] Cek Size bucket di SeaweedFS..."
    echo "MinIO    " 
    ./mc du "$SOURCE/$bucket_name"
    echo "SeaweedFS" 
    ./mc du "$TARGET/$bucket_name"


    if [ $? -eq 0 ]; then
        echo "Sukses: Bucket $bucket_name berhasil dimigrasi."
    else
        echo "Error: Terjadi kendala saat migrasi $bucket_name."
    fi
    echo ""

done < "$BUCKET_LIST"

echo "--- Semua proses migrasi selesai! ---"
