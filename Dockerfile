# 意図的に既知の脆弱性（CVE）を含む検証用の古いベースイメージを使用
FROM debian:bullseye-slim

# 動作確認用の軽量なパッケージとコマンドのみを配置
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

CMD ["echo", "Trivy vulnerability scan test container"]
