# moj-chizu-pipeline

## 前提環境

- **Windows 11** を前提とする。**WSL は前提にしない**。
- **PowerShell 5.1+（推奨: PowerShell 7 `pwsh`）** … パイプラインの `.ps1` と `mojxml-rs` の取得（`35_install_mojxml_rs.ps1`）を実行する。
- Python を使う処理を追加する場合は、**仮想環境を有効化したうえで** `python` を実行する（本リポジトリの方針）。

法務省地図XMLを取得し、GeoParquet へ変換して分析するためのパイプラインです。  
詳細手順は各ディレクトリの `knowledge.md` / `about-mojxml-rs.md` に任せ、ここでは全体像と実行順のみまとめます。

## 最短フロー

1. **ダウンロード**（`01-download-mojxml/`）  
   URL 一覧取得 → ZIP 取得 → 件数・不足確認。ZIP は `data/01-raw/`、一覧・進捗・失敗・不足リストは **`data/00-list/`**（`url-list` / `downloaded` / `failed` / `skipped` / `missing` 等）。
2. **変換ツールの準備**（初回または環境構築時）  
   リポジトリルートで `pwsh -File .\02-convert-moj-chizu\35_install_mojxml_rs.ps1` を実行し、`vendor/mojxml-rs/mojxml-rs.exe` を展開する。
3. **変換**（`02-convert-moj-chizu/`）  
   `40_convert_to_parquet.ps1` が PATH の `mojxml-rs` が無くても、上記 `vendor` 内の `mojxml-rs.exe` を自動利用する。  
   `mojxml-rs` の GeoParquet 出力ジオメトリは既定で **WGS84（EPSG:4326 相当）**（厳密は生成ファイルのメタデータで確認）。
4. **分析**（`03-analysis-moj-chizu/`）  
   `50_run_analysis.ps1` で `data/02-parquet` を入力にし、集計メモ等を `data/03-work/` に出力する。

## Git で管理しないもの（`.gitignore`）

- `data/` … 取得データ・変換・作業成果（容量大）。
- `02-convert-moj-chizu/vendor/` … ダウンロードした `mojxml-rs` バイナリ。クローン後は `35_install_mojxml_rs.ps1` を再実行する。

## ディレクトリ構成

```text
.
├── .cursor/                              # Cursor 設定用
│   └── plans/
│       └── readme最適化_b8bccecc.plan.md
├── .gitignore                            # data/ と vendor/ などを除外
├── 01-download-mojxml/                   # ダウンロード工程
│   ├── knowledge.md                    # 運用・API・件数判定の詳細
│   ├── 10_fetch_url_list.ps1           # URL 一覧 → data/00-list/url-list-YYYY.txt
│   ├── 20_download_zip.ps1             # 一覧から ZIP を 01-raw へ、ログは data/00-list/
│   ├── 25_show_download_progress.ps1   # 進捗をファイル数だけ表示（既定は軽量・ZIP中身は読まない）
│   └── 30_verify_download_count.ps1    # 件数検証・data/00-list/missing-YYYY.txt
├── 02-convert-moj-chizu/               # 変換工程
│   ├── 35_install_mojxml_rs.ps1        # mojxml-rs Windows バイナリ取得（PowerShell）
│   ├── about-mojxml-rs.md              # ツール仕様・本プロジェクトでの導入
│   ├── vendor/mojxml-rs/mojxml-rs.exe  # 上記で展開（Git 対象外）
│   └── 40_convert_to_parquet.ps1       # GeoParquet 変換（vendor フォールバックあり）
├── 03-analysis-moj-chizu/              # 分析工程
│   └── 50_run_analysis.ps1             # 簡易サマリ・一覧を 03-work に出力
├── data/                               # データ置き場（Git 対象外）
│   ├── 00-list/                        # ダウンロード用リスト・進捗ログ（url-list / downloaded / failed / skipped / missing 等）
│   ├── 01-raw/                         # 元 ZIP 等
│   ├── 02-parquet/                     # 変換結果
│   └── 03-work/                        # 分析成果・メモ
└── readme.md
```

## 実行例（PowerShell）

リポジトリルートで実行する例（パス省略時は `data\...` の既定が使われる）:

```powershell
pwsh -File .\01-download-mojxml\10_fetch_url_list.ps1 -Year 2025
pwsh -File .\01-download-mojxml\20_download_zip.ps1
pwsh -File .\01-download-mojxml\25_show_download_progress.ps1
pwsh -File .\01-download-mojxml\30_verify_download_count.ps1 -Year 2025 -Expected 2006
```

変換例（都道府県コード `47`・年度 `2025`）:

```powershell
pwsh -File .\02-convert-moj-chizu\40_convert_to_parquet.ps1 -Year 2025 -Pref 47
```

分析例:

```powershell
pwsh -File .\03-analysis-moj-chizu\50_run_analysis.ps1 -Year 2025
```

## 詳細ドキュメント

- ダウンロード運用: `01-download-mojxml/knowledge.md`
- 変換ツール・導入: `02-convert-moj-chizu/about-mojxml-rs.md`

## 運用ルール

- ディレクトリ構成や主要ファイル名を変更した場合は、同じコミットで `readme.md` も更新する。
