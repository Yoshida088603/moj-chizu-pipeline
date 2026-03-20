#!/usr/bin/env bash
set -euo pipefail

# 役割:
# - G空間情報センターAPI(resource_search)から対象年のZIP URL一覧を取得する
# - 結果をローカルファイルに保存する
#
# 例:
#   ./10_fetch_url_list.sh 2025 ../../data/01-raw/url-list-2025.txt

year="${1:-2025}"
out_file="${2:-../../data/01-raw/url-list-${year}.txt}"

echo "TODO: year=${year} のURL一覧を ${out_file} に出力する処理を実装"
