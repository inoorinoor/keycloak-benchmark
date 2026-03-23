#!/usr/bin/env bash
set -euo pipefail

# Path to keycloak-ydb-extension module.
# Override with YDB_EXTENSION_DIR env variable if projects are not side by side.
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
YDB_EXTENSION_DIR="${YDB_EXTENSION_DIR:-$SCRIPT_DIR/../../../../ydb-java-dialects/keycloak-ydb-extension}"

if [ ! -d "$YDB_EXTENSION_DIR/core" ]; then
  echo "Error: keycloak-ydb-extension not found at $YDB_EXTENSION_DIR"
  echo "Set YDB_EXTENSION_DIR env variable to the correct path."
  exit 1
fi

echo "=== Building keycloak-ydb-extension ==="
mvn -f "$YDB_EXTENSION_DIR/core/pom.xml" clean package -q

JAR_FILE="$YDB_EXTENSION_DIR/core/target/keycloak-ydb-extension-1.0-SNAPSHOT.jar"
if [ ! -f "$JAR_FILE" ]; then
  echo "Error: JAR not found at $JAR_FILE"
  exit 1
fi

echo "=== Copying JAR to ydb-providers/ ==="
mkdir -p "$SCRIPT_DIR/ydb-providers"
cp "$JAR_FILE" "$SCRIPT_DIR/ydb-providers/keycloak-ydb-extension-1.0-SNAPSHOT.jar"

echo "=== Starting YDB stack ==="
docker compose -f "$SCRIPT_DIR/keycloak-ydb.yml" up -d

echo ""
echo "YDB stack is starting."
echo "  Keycloak (via retry-proxy): http://localhost:9090"
echo "  Admin: admin / admin"