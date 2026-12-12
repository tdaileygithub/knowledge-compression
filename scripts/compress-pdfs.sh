#!/usr/bin/env bash
set -euo pipefail

PDF_DIR="${1:-static/pdfs}"
PDF_SETTINGS="${PDF_SETTINGS:-/ebook}"
MAX_MIB="${MAX_MIB:-25}"
MAX_BYTES=$((MAX_MIB * 1024 * 1024))

if ! command -v gs >/dev/null 2>&1; then
  echo "Error: Ghostscript (gs) is not installed." >&2
  echo "Install it inside the devcontainer with:" >&2
  echo "  apt-get update && apt-get install -y --no-install-recommends ghostscript" >&2
  exit 1
fi

if [ ! -d "${PDF_DIR}" ]; then
  echo "Error: directory not found: ${PDF_DIR}" >&2
  exit 1
fi

tmpfile=""
cleanup() {
  if [ -n "${tmpfile}" ] && [ -f "${tmpfile}" ]; then
    rm -f "${tmpfile}"
  fi
}
trap cleanup EXIT

found=0
oversized=0

while IFS= read -r -d '' pdf; do
  found=1
  orig_size=$(stat -c%s "${pdf}")
  tmpfile="$(mktemp "${pdf}.XXXXXX.tmp")"

  gs -sDEVICE=pdfwrite \
    -dCompatibilityLevel=1.4 \
    -dPDFSETTINGS="${PDF_SETTINGS}" \
    -dNOPAUSE \
    -dQUIET \
    -dBATCH \
    -sOutputFile="${tmpfile}" \
    "${pdf}"

  new_size=$(stat -c%s "${tmpfile}")

  if [ "${new_size}" -lt "${orig_size}" ]; then
    mv "${tmpfile}" "${pdf}"
    final_size="${new_size}"
    printf "%s: %.2f MiB -> %.2f MiB\n" \
      "${pdf}" \
      "$(awk "BEGIN {printf \"%.2f\", ${orig_size}/1048576}")" \
      "$(awk "BEGIN {printf \"%.2f\", ${new_size}/1048576}")"
  else
    rm -f "${tmpfile}"
    final_size="${orig_size}"
    printf "%s: kept original (%.2f MiB)\n" \
      "${pdf}" \
      "$(awk "BEGIN {printf \"%.2f\", ${orig_size}/1048576}")"
  fi
  tmpfile=""

  if [ "${final_size}" -gt "${MAX_BYTES}" ]; then
    oversized=1
    printf "  WARNING: %s still exceeds %d MiB (try PDF_SETTINGS=/screen)\n" \
      "${pdf}" "${MAX_MIB}" >&2
  fi
done < <(find "${PDF_DIR}" -type f -name '*.pdf' -print0 | sort -z)

if [ "${found}" -eq 0 ]; then
  echo "No PDF files found in ${PDF_DIR}."
fi

if [ "${oversized}" -ne 0 ]; then
  exit 1
fi
