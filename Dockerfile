# 意図的に既知の脆弱性（CVE）を含む検証用の古いベースイメージを使用
FROM debian:bullseye-slim

# ベースイメージ内のOSパッケージ（libc, openssl等）に既知のCVEが含まれるため、
# apt-get での追加インストールは行わずシンプルに構成する
CMD ["echo", "Trivy vulnerability scan test container"]
