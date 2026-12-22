# 軽量かつ最新のベースイメージを使用し、利用可能なセキュリティ修正を適用した安全な検証用 Dockerfile
# 実験時は各自の作業ブランチでベースイメージやパッケージを変更し、Trivy の Fail / Pass を確認してください
FROM alpine:latest

RUN apk upgrade --no-cache

CMD ["echo", "Trivy safe container baseline"]
