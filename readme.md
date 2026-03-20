# moj-chizu-pipeline

法務省地図XMLを取得し、GeoParquetへ変換して分析するためのパイプラインです。
初見の入口として、全体像と実行順だけをこのREADMEに集約しています。

## 最短フロー
1. `01-download-mojxml/` でURL一覧作成・ZIP取得・件数確認を行い、`data/01-raw/` を準備
2. `02-convert-moj-chizu/` で `mojxml-rs` を使って `data/02-parquet/` を作成
3. `03-analysis-moj-chizu/` で分析し、成果物を `data/03-work/` に出力

## ディレクトリ構成
```text
.
├── .cursor/                              # Cursor設定用ディレクトリ
│   └── plans/
│       └── readme最適化_b8bccecc.plan.md # README最適化プラン用ファイル
├── .gitignore                            # Git除外設定用ファイル（data/ を除外）
├── 01-download-mojxml/                   # ダウンロード工程用ディレクトリ
│   ├── knowledge.md                      # 事前調査メモ用ファイル
│   ├── 10_fetch_url_list.sh              # URL一覧作成用スクリプト
│   ├── 20_download_zip.sh                # ZIPダウンロード用スクリプト
│   └── 30_verify_download_count.sh       # ダウンロード件数確認用スクリプト
├── 02-convert-moj-chizu/                 # 変換工程用ディレクトリ
│   ├── about-mojxml-rs.md                # mojxml-rs 仕様メモ用ファイル
│   └── 40_convert_to_parquet.sh          # GeoParquet変換用スクリプト
├── 03-analysis-moj-chizu/                # 分析工程用ディレクトリ
│   └── 50_run_analysis.sh                # 分析実行用スクリプト
├── data/                                 # データ保管用ディレクトリ（Git管理対象外）
│   ├── 01-raw/                           # 元データ保管用ディレクトリ
│   ├── 02-parquet/                       # 変換後データ保管用ディレクトリ
│   └── 03-work/                          # 分析成果物保管用ディレクトリ
└── readme.md                             # プロジェクト概要用ファイル
```

## 詳細ドキュメント
- ダウンロード運用: `01-download-mojxml/knowledge.md`
- 変換ツール仕様: `02-convert-moj-chizu/about-mojxml-rs.md`

## 運用ルール
- ディレクトリ構成や主要ファイル名を変更した場合は、同じコミットで `readme.md` も更新する。