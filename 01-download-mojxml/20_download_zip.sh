#!/usr/bin/env bash
set -euo pipefail

# 役割:
# - URL一覧ファイルを読み込み、ZIPを data/01-raw にダウンロードする
#
# 例:
#   ./20_download_zip.sh ../../data/01-raw/url-list-2025.txt ../../data/01-raw

url_list_file="${1:-../../data/01-raw/url-list-2025.txt}"
dst_dir="${2:-../../data/01-raw}"

echo "TODO: ${url_list_file} を使って ${dst_dir} へZIPをダウンロードする処理を実装"
