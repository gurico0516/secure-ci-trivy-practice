# secure-ci-trivy-practice

GitHub Actions 上で **Trivy** を実行し、コンテナイメージの既知の脆弱性（CVE）を検知・防御する CI パイプラインの実装例です。

## 概要

`main` ブランチへの `push` および `pull_request` をトリガーとして Docker イメージをビルドし、`aquasecurity/trivy-action` による脆弱性スキャンを実行します。修正可能な `CRITICAL` または `HIGH` の脆弱性が検知された場合は `exit-code: 1` でジョブを失敗させ、脆弱なイメージを含む PR のマージをブロックします。

## ファイル構成

- `.github/workflows/trivy.yml`: Trivy コンテナ脆弱性スキャン用 GitHub Actions ワークフロー
- `Dockerfile`（検証ブランチ `test/trivy-cve-detection`）: 動作確認用の古いベースイメージ（`debian:11.0-slim`）を用いたテスト用 Dockerfile

## 実装しているセキュリティ対策

### 1. サプライチェーン攻撃対策
2026年3月に発生した Trivy 悪意あるリリース事件等のサプライチェーン攻撃リスクを低減するため、以下を徹底しています。

- **完全なコミットハッシュ（SHA）によるピン留め**:
  - `actions/checkout`（`v7.0.1`）および `aquasecurity/trivy-action`（`v0.36.0`）をタグやブランチ名ではなく、40文字のコミット SHA で固定しています。
- **最小権限の原則（Least Privilege）**:
  - ワークフローの `permissions` を `contents: read` のみに制限し、不要な書き込み権限を付与していません。
- **外部 Action 依存の最小化**:
  - コンテナイメージのビルドには外部のサードパーティ Action を使わず、ランナー標準の `docker build` コマンドのみを使用しています。

### 2. 脆弱性スキャン設定（実務考慮）
- **`severity: 'CRITICAL,HIGH'` / `exit-code: '1'`**: 重大度の高い脆弱性のみをゲート条件として CI を失敗させます。
- **`ignore-unfixed: true`**: 修正パッチが存在しない未修正の脆弱性（`--ignore-unfixed`）を除外し、開発が不要にブロックされるのを防ぎます。

## 動作確認

検証用ブランチ `test/trivy-cve-detection` にて、`debian:11.0-slim`（2021年リリース）をベースとした `Dockerfile` を追加し、[PR #1](https://github.com/gurico0516/secure-ci-trivy-practice/pull/1) を作成しました。

- **結果**: `Build Docker image` は成功し、`Run Trivy vulnerability scanner` ステップで修正可能な `CRITICAL` / `HIGH` の CVE を検知して期待通りジョブが失敗（`failure`）することを確認済みです。
