#!/usr/bin/env bash
set -euo pipefail

# 役割:
# - data/02-parquet を入力に分析処理を実行する
# - 分析成果物を data/03-work に出力する
#
# 例:
#   ./50_run_analysis.sh 2025 ../../data/02-parquet ../../data/03-work

year="${1:-2025}"
src_dir="${2:-../../data/02-parquet}"
out_dir="${3:-../../data/03-work}"

echo "TODO: ${src_dir} を分析して ${out_dir} に成果物を出力する処理を実装"
