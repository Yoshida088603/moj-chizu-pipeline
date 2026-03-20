#!/usr/bin/env bash
set -euo pipefail

# 役割:
# - ダウンロード済みZIP件数を確認する
# - 期待件数と一致するか判定する
#
# 例:
#   ./30_verify_download_count.sh 2025 2006 ../../data/01-raw

year="${1:-2025}"
expected="${2:-2006}"
src_dir="${3:-../../data/01-raw}"

echo "TODO: ${src_dir} 内の *${year}*.zip 件数を数えて ${expected} と比較する処理を実装"
