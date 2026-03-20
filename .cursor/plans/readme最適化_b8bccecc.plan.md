---
name: README最適化
overview: "`readme.md` を初見メンバーが短時間で全体像を把握できる構成に再編し、短めの分量で迷わず次アクションに進める内容へ最適化する。"
todos:
  - id: review-current
    content: 現行`readme.md`の情報を短文化方針で棚卸し（残す/削るを決定）
    status: completed
  - id: rewrite-structure
    content: 概要・最短フロー・構成図・参照先の4セクションで再構成
    status: completed
  - id: align-links
    content: "`knowledge.md`と`about-mojxml-rs.md`への導線を確認して整合させる"
    status: completed
  - id: final-polish
    content: 1〜2画面想定の分量に圧縮し、表現を初見向けに統一
    status: completed
isProject: false
---

# README最適化プラン

## 前提環境

- 本プロジェクトの前提環境は **Windows 11 + PowerShell**。
- WSLは前提としない。

## ゴール

- 初見メンバーが `moj-chizu-pipeline` の目的・流れ・入口を 1〜2 画面で把握できる状態にする
- 詳細運用は `01-download-mojxml/knowledge.md` などへ委譲し、READMEは「地図」として機能させる

## 変更方針

- 構成を「概要 -> 最短実行フロー -> ディレクトリ役割 -> 参照先」に統一
- 既存のASCIIツリーは維持しつつ、説明は1行コメントで簡潔化
- 重複説明（README内での詳細手順や長文背景）は削除し、詳細はリンクへ集約

## 反映内容（`readme.md`）

- `プロジェクト概要` セクション
  - 何をするパイプラインか（ダウンロード/変換/分析）を2〜3行で明記
- `最短フロー` セクション
  - 1. 収集 (`data/01-raw`) 2) 変換 (`data/02-parquet`) 3) 分析 (`data/03-work`) を3行で提示
- `ディレクトリ構成` セクション
  - 現在の実体に一致するツリーを記載
  - 各フォルダ/主要ファイルの役割コメントを短文化
- `詳細ドキュメント` セクション
  - `01-download-mojxml/knowledge.md`
  - `02-convert-moj-chizu/about-mojxml-rs.md`
  - 必要なら将来追加する運用ノートへの導線を1行追加

## スコープ外（READMEには入れない）

- API仕様の詳細、障害対応の詳細手順、年次件数の細かな判断ロジック
- 実行スクリプトの実装詳細（READMEでは役割のみ記載）

