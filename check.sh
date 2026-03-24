#!/usr/bin/env bash
set -euo pipefail

# 1. Find the template
if [ -n "$INPUT_TEMPLATE_PATH" ]; then
  TEMPLATE_FILE="$INPUT_TEMPLATE_PATH"
else
  for candidate in \
    .github/PULL_REQUEST_TEMPLATE.md \
    .github/pull_request_template.md \
    PULL_REQUEST_TEMPLATE.md \
    pull_request_template.md \
    docs/PULL_REQUEST_TEMPLATE.md \
    docs/pull_request_template.md; do
    if [ -f "$candidate" ]; then
      TEMPLATE_FILE="$candidate"
      break
    fi
  done
fi

if [ -z "${TEMPLATE_FILE:-}" ] || [ ! -f "$TEMPLATE_FILE" ]; then
  echo "::warning::No PR template found. Skipping check."
  exit 0
fi

echo "Using template: $TEMPLATE_FILE"

# 2. Check for empty body
if [ -z "${PR_BODY:-}" ]; then
  echo "::error::PR description is empty. Please fill in the PR template."
  exit 1
fi

# 3. Normalize and compare (strip HTML comments, collapse whitespace, trim)
normalize() {
  sed '/^<!--.*-->$/d' | tr -s '[:space:]' ' ' | sed 's/^ //;s/ $//'
}

TEMPLATE_NORM=$(normalize < "$TEMPLATE_FILE")
BODY_NORM=$(printf '%s' "$PR_BODY" | normalize)

if [ "$BODY_NORM" = "$TEMPLATE_NORM" ]; then
  echo "::error::PR description is identical to the template. Please fill in the details."
  exit 1
fi

# 4. Check placeholders
if [ -n "$INPUT_PLACEHOLDERS" ]; then
  IFS=',' read -ra PLACEHOLDERS <<< "$INPUT_PLACEHOLDERS"
else
  # Auto-detect: lines that look like instructional placeholder text
  mapfile -t PLACEHOLDERS < <(
    grep -iE '(please|should|describe|include|add|write|explain)' "$TEMPLATE_FILE" \
      | sed 's/^[[:space:]]*//' \
      | grep -v '^#' \
      | grep -v '^<'
  )
fi

if [ ${#PLACEHOLDERS[@]} -eq 0 ]; then
  echo "PR description check passed (no placeholders to verify)."
  exit 0
fi

ALL_PRESENT=true
for placeholder in "${PLACEHOLDERS[@]}"; do
  placeholder=$(echo "$placeholder" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
  if ! printf '%s' "$PR_BODY" | grep -qF "$placeholder"; then
    ALL_PRESENT=false
    break
  fi
done

if [ "$ALL_PRESENT" = true ]; then
  echo "::error::PR description still contains all placeholder texts from the template. Please replace them with actual content."
  exit 1
fi

echo "PR description check passed."
