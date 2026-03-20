#!/usr/bin/env bash
set -euo pipefail

# 役割:
# - mojxml-rs を使って data/01-raw のZIP/XMLを GeoParquet に変換する
# - 変換結果を data/02-parquet に保存する
#
# 例:
#   ./40_convert_to_parquet.sh 2025 47 ../../data/01-raw ../../data/02-parquet

year="${1:-2025}"
pref="${2:-47}"
src_dir="${3:-../../data/01-raw}"
dst_dir="${4:-../../data/02-parquet}"

echo "TODO: ${src_dir}/${pref}*.zip -> ${dst_dir}/moj-${year}-${pref}.parquet へ変換する処理を実装"
