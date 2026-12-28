# Log4j Core の比較用イメージ

Trivy と Grype で同じ入力を使うための Docker イメージです。各 tar は
`linux/amd64` 向けで、`FROM scratch` に未変更の JAR を 1 つだけ追加しました。
検査専用です。イメージを起動したり、アプリケーションに組み込んだりしないでください。

| ファイル | イメージタグ |
| --- | --- |
| `2.14.1.tar` | `bteam/log4j-core:2.14.1` |
| `2.15.0.tar` | `bteam/log4j-core:2.15.0` |
| `2.17.1.tar` | `bteam/log4j-core:2.17.1` |

## 検査方法

Trivy v0.76.1 と脆弱性 DB・Java DB を準備したオフライン環境で、
このディレクトリから実行します。tar はそのまま読み込めます。

```sh
sha256sum -c SHA256SUMS
trivy --version
for v in 2.14.1 2.15.0 2.17.1; do
  trivy image --input "$v.tar" --scanners vuln --offline-scan \
    --skip-db-update --skip-java-db-update --format json --output "$v.json"
done
```

比較時はツールのバージョンと DB の更新日時も記録してください。
リポジトリ直下の CI はルートの Dockerfile を対象とするため、これらの tar は別途検査します。

## イメージの構成

```dockerfile
FROM scratch
ARG VERSION
COPY log4j-core-${VERSION}.jar /app/log4j-core.jar
```

JAR の配布元は [Maven Central の Apache Log4j Core](https://repo.maven.apache.org/maven2/org/apache/logging/log4j/log4j-core/) です。
各 JAR の `META-INF/LICENSE` と `META-INF/NOTICE` を保持しています。
