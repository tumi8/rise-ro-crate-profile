#!/usr/bin/env bash
# Build GitLab Pages: generates versioned profile pages from git tags.
# Usage: ./build_pages.sh
#
# Released versions (git tags) are built from the files committed at that tag, so they stay
# exactly as released and are not affected by later changes to the generator or its dependencies.
# Only the "dev" version is generated from the current commit with generate_profile.py.
# For each version, rise-ro-crate-profile.md is converted to index.html via Pandoc and the
# companion files are copied into public/<version>/. Creates a root redirect to the latest version.

set -euo pipefail

# Always run from the repository root (one level up from utils/)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

OUTPUT_DIR="public"
# rise_ro_crate_profile_pydantic.py is the name of rise_ro_crate_profile.py in versions up to 1.0.1
COMPANION_FILES="\
types.csv vocabulary.csv context.jsonld \
ro-crate-metadata.json rise-ro-crate-profile-structure.svg \
rise-ro-crate-profile-schema.json rise-ro-crate-profile.ts \
rise_ro_crate_profile.py rise_ro_crate_profile_pydantic.py"

# Build one version page.
# $1: source directory containing profile_definition.json, resources/ and generated_profile/
# $2: target directory
# $3: suffix for the page titles (e.g. " (dev)")
build_version() {
    local SRC="$1" DEST="$2" SUFFIX="$3"
    mkdir -p "$DEST"

    # Extract titles from profile metadata
    local TITLE TAB_TITLE
    TITLE=$(python -c "import json, sys; print(json.load(open(sys.argv[1]))['metadata']['name'])" "$SRC/profile_definition.json")
    TAB_TITLE=$(python -c "import json, sys; print(json.load(open(sys.argv[1]))['metadata']['name_short'])" "$SRC/profile_definition.json")

    # Convert markdown to HTML with Pandoc
    pandoc "$SRC/generated_profile/rise-ro-crate-profile.md" \
        -o "$DEST/index.html" \
        --standalone \
        --template="$SRC/resources/page_template.html" \
        --metadata title="$TITLE$SUFFIX" \
        --metadata tabtitle="$TAB_TITLE$SUFFIX" \
        --from=gfm

    # Copy companion files
    for FILE in $COMPANION_FILES; do
        if [ -f "$SRC/generated_profile/$FILE" ]; then
            cp "$SRC/generated_profile/$FILE" "$DEST/"
        fi
    done

    # Copy favicon from resources (not generated)
    if [ -f "$SRC/resources/favicon.svg" ]; then
        cp "$SRC/resources/favicon.svg" "$DEST/"
    fi

    echo "    -> Built $DEST/"
}

rm -rf "$OUTPUT_DIR"
mkdir -p "$OUTPUT_DIR"

# Collect all tags (sorted by version)
TAGS=$(git tag -l --sort=version:refname)

if [ -z "$TAGS" ]; then
    echo "No tags found. Nothing to build."
    exit 0
fi

LATEST_TAG=""
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

for TAG in $TAGS; do
    echo "=== Building version: $TAG ==="

    # Extract the files committed at the tag (no checkout, the working tree stays untouched)
    TAG_DIR="$TMP_DIR/$TAG"
    mkdir -p "$TAG_DIR"
    git archive "$TAG" profile_definition.json resources generated_profile | tar -x -C "$TAG_DIR"

    build_version "$TAG_DIR" "$OUTPUT_DIR/$TAG" ""
    LATEST_TAG="$TAG"
done

# Build "dev" version from current commit
echo "=== Building version: dev ==="
python generate_profile.py
build_version "." "$OUTPUT_DIR/dev" " (dev)"

# Create root redirect to latest tagged version
cat > "$OUTPUT_DIR/index.html" <<EOF
<!DOCTYPE html>
<html>
<head>
  <meta http-equiv="refresh" content="0; url=$LATEST_TAG/" />
  <title>Redirecting...</title>
</head>
<body>
  <p>Redirecting to <a href="$LATEST_TAG/">latest version ($LATEST_TAG)</a>...</p>
</body>
</html>
EOF

echo ""
echo "=== Done! Built versions: $TAGS + dev ==="
echo "=== Root redirects to: $LATEST_TAG ==="
