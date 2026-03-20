# 実装・検証プラン

## 進め方（パイプライン順）

`01-download-mojxml/10_fetch_url_list.ps1` から**番号順に**実行し、各段階で期待どおり動くことを確認しながら実装を進める。

1. `01-download-mojxml/10_fetch_url_list.ps1` … URL 一覧取得
2. `01-download-mojxml/20_download_zip.ps1` … ZIP ダウンロード
3. `01-download-mojxml/30_verify_download_count.ps1` … 件数・不足確認
4. `02-convert-moj-chizu/35_install_mojxml_rs.ps1` … 初回のみ（必要時）
5. `02-convert-moj-chizu/40_convert_to_parquet.ps1` … GeoParquet 変換
6. `03-analysis-moj-chizu/50_run_analysis.ps1` … 分析出力

前段が問題なければ次へ進む。失敗した段階で修正してから続ける。

---

## AI / エージェント向けルール（このリポジトリ）

**ユーザーが明示的に依頼したときだけ**ターミナルでスクリプトを実行する。勝手に実行しない。

- **ナイスクリップ**等の機能を、依頼なく起動・実行しない。
- 依頼なく**新規スクリプトの追加**や**既存スクリプトの実行**をしない（本ドキュメントへの**記録・追記**はユーザー指示に従う）。

作業内容のメモや方針は、この `plan.md` やユーザー指定のドキュメントに**書いて残す**ことはよいが、上記の自動実行・勝手なツール利用は行わない。


## 実装結果ログ

（新しい記録は**上に**追記すると読みやすい）

### 2026-03-20 20:29:42（ローカル時刻・記録追記時）

| 項目 | 内容 |
|------|------|
| 種別 | **実装**（スクリプト改修・ドキュメント） |
| 対象 | `01-download-mojxml/20_download_zip.ps1` / `01-download-mojxml/knowledge.md` |
| 内容 | リストの ZIP 名と `data/01-raw` を照合。起動時にユニーク件数・既存完全ZIP件数を表示。**完全な ZIP のみスキップ**（先頭 `PK` ＋ 末尾付近の EOCD `PK\x05\x06`）。未完了（先頭は ZIP だが EOCD なし）は削除せず `curl -C -` で続きから取得。0 バイトや ZIP でない残骸は削除して再取得。 |
| 検証 | 未実行（長時間ダウンロードのため。必要に応じて手元で `20_download_zip.ps1` を実行して確認） |

### 2026-03-20 20:25:08（ローカル時刻）

| 項目 | 内容 |
|------|------|
| ステップ | `01-download-mojxml/10_fetch_url_list.ps1` |
| 結果 | **成功** |
| 引数 | `-Year 2025` |
| 出力 | `data/00-list/url-list-2025.txt` |
| 件数 | URL **2006** 件 |
| 実行環境メモ | `pwsh` が PATH に無かったため `powershell.exe -NoProfile -ExecutionPolicy Bypass -File ...` で実行 |
