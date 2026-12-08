# 意図的に既知の脆弱性（CVE）を含む検証用の古い固定タグ（2021年リリース）を使用
# ※ rollingタグ（debian:bullseye-slim）は定期リビルドで修正済みになるため、
#   --ignore-unfixed 有効時でも検知されるよう未更新のバージョンタグを指定
FROM debian:11.0-slim

CMD ["echo", "Trivy vulnerability scan test container"]
