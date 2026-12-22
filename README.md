# secure-ci-trivy-practice

AIIT「セキュアプログラミング」グループワーク（**Bチーム**）の共同実験用リポジトリです。  
GitHub Actions 上で **Trivy** を実行し、コンテナイメージの既知の脆弱性（CVE）を検知・ブロック（`CRITICAL` / `HIGH` で Fail）する CI パイプラインを各自で体験・検証します。

---

## 1. リポジトリの目的

- AIIT「セキュアプログラミング」グループワーク（Bチーム）メンバー向けの共同実験環境
- 各自で Issue や Pull Request（PR）を作成し、GitHub Actions 上での Trivy によるコンテナ脆弱性スキャン（`CRITICAL` / `HIGH` 検知時にジョブが Fail する挙動）を体験・検証する場

### ファイル構成

- `.github/workflows/trivy.yml`: Trivy コンテナ脆弱性スキャン用 GitHub Actions ワークフロー
- `Dockerfile`（検証ブランチ `test/trivy-cve-detection` など）: 実験用の Dockerfile

---

## 2. 実験のやり方（メンバー向け手順）

`main` ブランチへは **直接 push せず**、必ず各自で作業ブランチを作成して PR を出してください。

1. **リポジトリをクローンし、作業ブランチを作成する**
   ```bash
   git clone https://github.com/gurico0516/secure-ci-trivy-practice.git
   cd secure-ci-trivy-practice
   git checkout -b exp/<自分の名前や実験内容>
   ```
   *(必要に応じて、先に GitHub 上で実験内容の Issue を立ててから進めると共有しやすくなります)*

2. **Dockerfile を追加・変更して push する**
   - 例: `Dockerfile` のベースイメージ（古い固定タグ / 最新イメージなど）やインストールするパッケージを変更する
   ```bash
   git add Dockerfile
   git commit -m "test: <実験内容の簡潔な説明>"
   git push -u origin exp/<自分の名前や実験内容>
   ```

3. **Pull Request を作成し、Actions の結果を確認する**
   - GitHub 上で `base: main` ← `compare: exp/<自分の名前や実験内容>` の PR を作成する
   - PR ページの **Checks** タブまたは **Actions** タブで、`Build and Scan Docker Image` ジョブが **Fail / Pass** することを確認する

4. **スキャン結果・バージョン情報を Artifact からダウンロードする**
   - 各 Actions 実行結果ページの **Artifacts** セクションにある `trivy-scan-report` をダウンロードできます（保存期間: 30日）
   - 同梱ファイル:
     - `trivy-results.json`: Trivy のスキャン結果（`--format json` で出力）
     - `trivy-version-and-db.txt`: 実行時の Trivy 本体バージョンおよび脆弱性 DB 更新日時（`trivy --version` 出力）
   - ※ `exit-code: 1` でジョブが Fail した場合でも、`if: always()` により Artifact は必ず保存されます。

### 既存の動作確認例

- 検証ブランチ `test/trivy-cve-detection`（[PR #1](https://github.com/gurico0516/secure-ci-trivy-practice/pull/1)）では、2021年リリースの固定タグ `debian:11.0-slim` を用いた `Dockerfile` で、`Build Docker image` が成功し、`Run Trivy vulnerability scanner` が修正可能な `CRITICAL` / `HIGH` の CVE を検知して期待通り **Fail** することを確認済みです。

---

## 3. ワークフローのセキュリティ設定・共通ルール

### セキュリティ設定（サプライチェーン攻撃対策）

2026年3月に発生した Trivy 悪意あるリリース事件等のサプライチェーン攻撃リスクを防ぐため、`.github/workflows/trivy.yml` では以下を徹底しています。

- **Actions の完全なコミット SHA 固定**（タグやブランチ名での参照を禁止）:
  - `actions/checkout`（`v7.0.1` / `3d3c42e5aac5ba805825da76410c181273ba90b1`）
  - `aquasecurity/trivy-action`（`v0.36.0` / `ed142fd0673e97e23eac54620cfb913e5ce36c25`）
  - `actions/upload-artifact`（`v7.0.2` / `cf430e030ddbb5b0abf93d22962f4752f3646cd9`）
- **最小権限の原則**: ワークフローの `permissions` を `contents: read` のみに制限
- **外部 Action 依存の最小化**: イメージビルドはランナー標準の `docker build` コマンドを使用
- **Trivy スキャン条件**:
  - `version: 'v0.76.1'`（チームで統一した安全なバージョンに固定）
  - `severity: 'CRITICAL,HIGH'` / `exit-code: '1'`（重大度の高い脆弱性検知でブロック）
  - `ignore-unfixed: true`（修正パッチが存在しない未修正の脆弱性は除外）
  - `format: 'json'` / `output: 'trivy-results.json'`（結果を JSON で保存）

### チーム共通ルール

- **Trivy の汚染バージョン（`v0.69.4`〜`v0.69.6`）は使用禁止**です。ローカルで試す場合もワークフローを変更する場合も必ず安全なバージョン（本リポジトリでは `v0.76.1`）を使用してください。
- 実行した **Trivy バージョンと DB 更新日時**（`trivy-version-and-db.txt`）はスキャン結果（`trivy-results.json`）とあわせて記録・保管してください。
- **検査対象は自作イメージまたは公開イメージのみ**とし、外部環境への攻撃的な操作は絶対に行わないでください。
- **OpenSSH は個人課題と重複するため、本グループワークの検査対象外**とします。

---

## 4. 注意事項（Public リポジトリ）

> [!CAUTION]
> このリポジトリは **Public（公開）** 設定です。以下は **絶対にコミット・Issue/PR へ投稿しないでください**。
> - **個人情報**（氏名、学籍番号、メールアドレス、連絡先など）
> - **学内限定資料**（講義スライド、配布資料、課題の解答やスクリーンショットの無断転載など）
> - **秘密情報**（API キー、GitHub トークン、パスワード、秘密鍵、`.env` ファイルなど）
