# 法務省地図XMLダウンロード・変換のための事前調査

## 前提環境
- 本ドキュメントの手順は **Windows 11 + PowerShell** を前提とする。
- **WSLは前提にしない**。

## 参考リンク
- [Qiita: 法務省地図XML関連メモ](https://qiita.com/T-ubu/items/bd029ca1410a5f89da48)
- [about-mojxml-rs](../02-convert-moj-chizu/about-mojxml-rs.md)

## 事前調査結果

## 目的
G空間情報センターから地図XMLを取得し、以下の3段階で処理する。

1. `data/01-raw` に元データ（zip/xml）を保存  
2. GeoParquetへ変換し `data/02-parquet` に保存  
3. 分析成果物を `data/03-work` に保存

## データ配置ルール
- `data/00-list`: ダウンロード用のURL一覧・進捗ログ（`url-list-YYYY.txt` / `downloaded-YYYY.txt` / `failed-YYYY.txt` / `skipped-YYYY.txt` / `missing-YYYY.txt` 等）
- `data/01-raw`: ダウンロードした元データ（再取得不要な原本）
- `data/02-parquet`: 変換後データ（分析入力）
- `data/03-work`: 集計結果、図、メモ、検証結果

上書き事故を防ぐため、都度サブフォルダを切る（例: `2025/`, `47_kagoshima/`）。

## 作業フロー（最小）
### 1) 地図XMLをダウンロード
- G空間情報センターで対象年度・対象地域を選択して取得
- ダウンロードファイルを `data/01-raw` に保存
- ファイル名は「年度_地域」単位で揃える

PowerShell例（Qiita準拠）:

```powershell
$jsonData = (curl.exe 'https://www.geospatial.jp/ckan/api/3/action/resource_search?query=name:-2025.zip&limit=2100' | ConvertFrom-Json)

New-Item -ItemType Directory -Force -Path ".\data\01-raw" | Out-Null

foreach ($r in $jsonData.result.results) {
  $outPath = Join-Path ".\data\01-raw" $r.name
  curl.exe -L $r.url -o $outPath
}
```

ダウンロード完了後の件数確認:

```powershell
(Get-ChildItem ".\data\01-raw\*2025*.zip").Count
```

運用判定（2025年版）:
- **2006件ダウンロードできていれば正常完了とみなす**
- 解凍不能ZIPがある場合は、対象ファイルを再ダウンロードして差し替える

次年度運用（2026年版想定）:
- 2026年版の公開日（想定: **4月15日**）以降に同手順を実施
- `resource_search` のクエリを `name:-2026.zip` に変更
- 正常判定は「その年の公開件数と一致」を採用（2026年は公開後に件数を確定）

### 2) GeoParquetに変換
`mojxml-rs` を使って zip/xml を GeoParquet へ変換する。
※ Qiita記事の実行例は FlatGeoBuf（`.fgb`）中心だが、本プロジェクトでは GeoParquet（`.parquet`）を採用する。

PowerShell例:

```powershell
mojxml-rs "..\data\02-parquet\moj-2025-47.parquet" "..\data\01-raw\47*.zip"
```

一時ディレクトリを指定する場合:

```powershell
mojxml-rs -t "D:\tmp\mojxml" "..\data\02-parquet\moj-2025-47.parquet" "..\data\01-raw\47*.zip"
```

### 3) 分析結果を整理
- 分析スクリプト/ノートブックを実行
- 出力（csv, png, md など）を `data/03-work` に保存
- `data/03-work` 内に `run-yyyymmdd.md` などの実行メモを残す

## 実行スクリプト方針（.ps1）
`.ps1` は役割が分かるように、**先頭に実行順の番号**を付ける。

想定本数（初期）: **6本**

1. `10_fetch_url_list.ps1`  
   APIを叩いて対象年のダウンロードURL一覧を作る（`data/00-list/url-list-YYYY.txt`）
2. `20_download_zip.ps1`  
   URL一覧を使って `data/01-raw` にZIPをダウンロード（進捗/失敗/スキップ一覧は `data/00-list/` に `downloaded-YYYY.txt` 等で出力）。  
   **再実行時**: リストのファイル名と `01-raw` を照合し、**完全な ZIP**（先頭 `PK` かつ末尾付近に EOCD）だけスキップ。0バイトや ZIP でない残骸は削除して取り直す。先頭は ZIP だが未完了のファイルは削除せず `curl -C -` で続きから取得。
3. `25_show_download_progress.ps1`  
   **進捗をファイル数だけ**表示（リスト行数・`01-raw` の `*.zip` 件数・リスト名で存在かつサイズ>0 の件数）。ZIP 内部は読まないのでダウンロード中でも軽い。完全性まで見る場合のみ `-VerifyZip`（重い・停止中推奨）。
4. `30_verify_download_count.ps1`  
   ダウンロード件数を確認（2025年は2006件、不足一覧を `data/00-list/missing-YYYY.txt` に出力）
5. `40_convert_to_parquet.ps1`（`02-convert-moj-chizu/`）  
   `mojxml-rs` で `data/02-parquet` に変換
6. `50_run_analysis.ps1`（`03-analysis-moj-chizu/`）  
   分析処理を実行して `data/03-work` に成果物を保存

## 実行例（Windows 11 / PowerShell）

リポジトリルートから:

```powershell
pwsh -File .\01-download-mojxml\10_fetch_url_list.ps1 -Year 2025
pwsh -File .\01-download-mojxml\20_download_zip.ps1
pwsh -File .\01-download-mojxml\25_show_download_progress.ps1
pwsh -File .\01-download-mojxml\30_verify_download_count.ps1 -Year 2025 -Expected 2006
```

補足:
- スクリプトを追加する場合も `60_...`, `70_...` のように10刻みで連番を維持する
- 年度は引数化（例: `2025`, `2026`）して再利用しやすくする

## 最低限のチェック項目
- `data/01-raw` に対象zipが揃っている（2025年は2006件）
- `data/02-parquet` に想定サイズの `.parquet` が生成されている
- `data/03-work` に分析結果と実行メモがある

