#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
DIST_DIR="${PACKAGE_ROOT}/dist"
APP_PATH="${DIST_DIR}/MetaNotesApp.app"
CONTENTS_PATH="${APP_PATH}/Contents"
EXECUTABLE_PATH="${CONTENTS_PATH}/MacOS/MetaNotesApp"
INFO_PLIST_PATH="${CONTENTS_PATH}/Info.plist"
DEFAULT_TEMPLATE_PATH="${PACKAGE_ROOT}/../Brief/Shot Log Template/Shot Log Template.csv"
ICON_PATH="${PACKAGE_ROOT}/Packaging/Resources/MetaNotesApp.icns"

swift build --package-path "${PACKAGE_ROOT}" -c release

BIN_PATH="$(swift build --package-path "${PACKAGE_ROOT}" --show-bin-path -c release)/MetaNotesApp"

if [[ ! -x "${BIN_PATH}" ]]; then
	printf 'Release executable not found: %s\n' "${BIN_PATH}" >&2
	exit 1
fi

if [[ ! -f "${PACKAGE_ROOT}/Packaging/Info.plist" ]]; then
	printf 'Bundle metadata not found: %s\n' "${PACKAGE_ROOT}/Packaging/Info.plist" >&2
	exit 1
fi

if [[ ! -f "${ICON_PATH}" ]]; then
	printf 'App icon not found: %s\n' "${ICON_PATH}" >&2
	exit 1
fi

rm -rf "${APP_PATH}"
install -d -m 755 "${CONTENTS_PATH}/MacOS" "${CONTENTS_PATH}/Resources"
install -m 755 "${BIN_PATH}" "${EXECUTABLE_PATH}"
install -m 644 "${PACKAGE_ROOT}/Packaging/Info.plist" "${INFO_PLIST_PATH}"
install -m 644 "${ICON_PATH}" "${CONTENTS_PATH}/Resources/MetaNotesApp.icns"

if [[ ! -f "${DEFAULT_TEMPLATE_PATH}" ]]; then
	printf 'Default Shot Log template not found: %s\n' "${DEFAULT_TEMPLATE_PATH}" >&2
	exit 1
fi
cp "${DEFAULT_TEMPLATE_PATH}" "${CONTENTS_PATH}/Resources/"

# Source files may carry Finder/quarantine metadata that invalidates a signed bundle.
xattr -rc "${CONTENTS_PATH}" 2>/dev/null || true

plutil -lint "${INFO_PLIST_PATH}" >/dev/null

if [[ ! -f "${CONTENTS_PATH}/Resources/MetaNotesApp.icns" ]]; then
	printf 'App icon was not copied into the bundle: %s\n' "${CONTENTS_PATH}/Resources/MetaNotesApp.icns" >&2
	exit 1
fi

printf 'Created app bundle: %s\n' "${APP_PATH}"
printf 'Executable: %s\n' "${EXECUTABLE_PATH}"
printf 'Metadata: %s\n' "${INFO_PLIST_PATH}"
printf 'App icon: %s\n' "${CONTENTS_PATH}/Resources/MetaNotesApp.icns"
