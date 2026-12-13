#!/usr/bin/env bash
set -euo pipefail

# Resolve the directory containing this script, even when invoked from another
# working directory or through symlinks.
SOURCE="${BASH_SOURCE[0]}"
while [[ -L "$SOURCE" ]]; do
  DIR="$(cd -P "$(dirname "$SOURCE")" >/dev/null 2>&1 && pwd)"
  SOURCE="$(readlink "$SOURCE")"
  [[ "$SOURCE" != /* ]] && SOURCE="$DIR/$SOURCE"
done
SCRIPT_DIR="$(cd -P "$(dirname "$SOURCE")" >/dev/null 2>&1 && pwd)"

cd "$SCRIPT_DIR"

if ! command -v zip >/dev/null 2>&1; then
  echo "Error: 'zip' command not found. Please install zip and try again." >&2
  exit 1
fi

REQUIRED_FILES=(
  "manifest.json"
  "blank.html"
  "title.js"
  "icon16.png"
  "icon32.png"
  "icon48.png"
  "icon128.png"
)

MISSING=()

for file in "${REQUIRED_FILES[@]}"; do
  if [[ ! -f "$file" ]]; then
    MISSING+=("$file")
  fi
done

if [[ ! -d "_locales" ]]; then
  MISSING+=("_locales/")
else
  # Verify default_locale from manifest.json has a directory (messages.json is checked in the loop below)
  if [[ -f "manifest.json" ]]; then
    DEFAULT_LOCALE="$(sed -n 's/.*"default_locale"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' manifest.json | head -n 1)"
    if [[ -n "$DEFAULT_LOCALE" && ! -d "_locales/${DEFAULT_LOCALE}" ]]; then
      MISSING+=("_locales/${DEFAULT_LOCALE}/messages.json")
    fi
  fi

  # Verify at least one locale exists and every locale directory has messages.json
  LOCALE_COUNT=0
  for locale_dir in _locales/*/; do
    if [[ -d "$locale_dir" ]]; then
      LOCALE_COUNT=$((LOCALE_COUNT + 1))
      if [[ ! -f "${locale_dir}messages.json" ]]; then
        MISSING+=("${locale_dir}messages.json")
      fi
    fi
  done

  if [[ "$LOCALE_COUNT" -eq 0 ]]; then
    MISSING+=("_locales/<locale>/messages.json")
  fi
fi

if [[ "${#MISSING[@]}" -gt 0 ]]; then
  echo "Error: Missing required extension files in $SCRIPT_DIR:" >&2
  for item in "${MISSING[@]}"; do
    echo "  - $item" >&2
  done
  exit 1
fi

OUTPUT_NAME="blanknewtabpage.zip"
OUTPUT_PATH="${SCRIPT_DIR}/${OUTPUT_NAME}"

# Clean up any previously packaged archive(s) so stale files cannot remain.
OLD_PACKAGES=()
shopt -s nullglob
for pkg in blanknewtabpage.zip blanknewtabpage-*.zip; do
  if [[ -e "$pkg" ]]; then
    OLD_PACKAGES+=("$pkg")
  fi
done
shopt -u nullglob
if [[ "${#OLD_PACKAGES[@]}" -gt 0 ]]; then
  echo "Removing old package(s): ${OLD_PACKAGES[*]}"
  rm -f "${OLD_PACKAGES[@]}"
fi

zip -r -q "$OUTPUT_PATH" "${REQUIRED_FILES[@]}" _locales -x "*.DS_Store" "*/.DS_Store"

echo "Created package: $OUTPUT_PATH"
