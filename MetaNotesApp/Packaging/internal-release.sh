#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
DIST_DIR="${PACKAGE_ROOT}/dist"
APP_PATH="${DIST_DIR}/MetaNotesApp.app"
EXECUTABLE_PATH="${APP_PATH}/Contents/MacOS/MetaNotesApp"
INFO_PLIST_PATH="${APP_PATH}/Contents/Info.plist"

if [[ "$(uname -m)" != "arm64" ]]; then
	printf 'Internal release currently supports Apple Silicon arm64 only.\n' >&2
	exit 2
fi

"${SCRIPT_DIR}/build-app.sh"

if [[ ! -x "${EXECUTABLE_PATH}" ]]; then
	printf 'Release executable not found: %s\n' "${EXECUTABLE_PATH}" >&2
	exit 1
fi

if [[ ! -f "${INFO_PLIST_PATH}" ]]; then
	printf 'Bundle metadata not found: %s\n' "${INFO_PLIST_PATH}" >&2
	exit 1
fi

if ! file "${EXECUTABLE_PATH}" | grep -q 'arm64'; then
	printf 'Release executable is not arm64: %s\n' "${EXECUTABLE_PATH}" >&2
	exit 1
fi

VERSION="$(plutil -extract CFBundleShortVersionString raw -o - "${INFO_PLIST_PATH}")"
BUILD="$(plutil -extract CFBundleVersion raw -o - "${INFO_PLIST_PATH}")"
ARCHIVE_PATH="${DIST_DIR}/MetaNotesApp-internal-arm64-v${VERSION}.zip"
CHECKSUM_PATH="${ARCHIVE_PATH}.sha256"

# Ad-hoc signing adds a local resource seal without requiring Developer ID credentials.
codesign --force --sign - "${EXECUTABLE_PATH}"
codesign --force --sign - "${APP_PATH}"
codesign --verify --deep --strict "${APP_PATH}"

rm -f "${ARCHIVE_PATH}" "${CHECKSUM_PATH}"
ditto -c -k --keepParent "${APP_PATH}" "${ARCHIVE_PATH}"
shasum -a 256 "${ARCHIVE_PATH}" > "${CHECKSUM_PATH}"

printf 'Created internal archive: %s\n' "${ARCHIVE_PATH}"
printf 'SHA-256: %s\n' "${CHECKSUM_PATH}"
printf 'Version: %s (build %s)\n' "${VERSION}" "${BUILD}"
printf 'Signature: ad-hoc (trusted internal use only)\n'
