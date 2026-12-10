#!/usr/bin/env bash
# Regression test for source sync manifest path resolution.

set -Eeuo pipefail

ROOT_DIR="$(dirname "$(dirname "$(realpath "$0")")")"
TEST_DIR=$(mktemp -d "${TMPDIR:-/tmp}/source-sync-manifest-test.XXXXXX")
trap 'rm -rf -- "$TEST_DIR"' EXIT

mkdir -p "$TEST_DIR/bin" "$TEST_DIR/home"
cat > "$TEST_DIR/bin/repo" <<'EOF'
#!/usr/bin/env bash
case "$1" in
  init|sync) exit 0 ;;
  *) exit 2 ;;
esac
EOF
chmod +x "$TEST_DIR/bin/repo"

WORK_DIR="$TEST_DIR/android source"
(
  cd "$ROOT_DIR"
  PATH="$TEST_DIR/bin:$PATH" HOME="$TEST_DIR/home" \
    bash source/sync_and_patch.sh \
      https://example.invalid/manifest.git main android-15.0 "$WORK_DIR"
)

MANIFEST="$WORK_DIR/.repo/local_manifests/treble_manifest.xml"
if [ ! -f "$MANIFEST" ] || ! grep -Fq 'revision="android-15.0"' "$MANIFEST"; then
  echo "[-] Treble manifest was not copied and updated during source sync." >&2
  exit 1
fi

echo "==> Source sync manifest path test passed."
