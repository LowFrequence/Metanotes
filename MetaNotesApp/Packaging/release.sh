#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
DIST_DIR="${PACKAGE_ROOT}/dist"
APP_PATH="${DIST_DIR}/MetaNotesApp.app"
EXECUTABLE_PATH="${APP_PATH}/Contents/MacOS/MetaNotesApp"
ENTITLEMENTS_PATH="${PACKAGE_ROOT}/Packaging/MetaNotesApp.entitlements"
SIGNED_ARCHIVE_PATH="${DIST_DIR}/MetaNotesApp-signed.zip"
NOTARIZED_ARCHIVE_PATH="${DIST_DIR}/MetaNotesApp-notarized.zip"
NOTARY_PROFILE="${NOTARY_PROFILE:-}"
IDENTITY="${DEVELOPER_ID_IDENTITY:-}"

fail() {
	printf 'S8-T05 หยุด: %s\n' "$1" >&2
	exit 1
}

if [[ -z "${IDENTITY}" ]]; then
	IDENTITY="$(security find-identity -v -p codesigning | awk -F'"' '/"Developer ID Application:/{print $2; exit}')"
fi

if [[ -z "${IDENTITY}" ]]; then
	printf 'ไม่พบ Developer ID Application identity ใน keychain ปัจจุบัน\n' >&2
	security find-identity -v -p codesigning >&2 || true
	exit 2
fi

[[ -n "${NOTARY_PROFILE}" ]] || fail 'ต้องกำหนด NOTARY_PROFILE ซึ่งเป็นชื่อ credential profile ใน Keychain'
[[ -f "${ENTITLEMENTS_PATH}" ]] || fail "ไม่พบ entitlements: ${ENTITLEMENTS_PATH}"

if ! xcrun notarytool history --keychain-profile "${NOTARY_PROFILE}" --output-format json >/dev/null 2>&1; then
	fail "ตรวจสอบ notarization profile ไม่ผ่าน: ${NOTARY_PROFILE}"
fi

"${SCRIPT_DIR}/build-app.sh"

[[ -x "${EXECUTABLE_PATH}" ]] || fail "ไม่พบ executable ใน app bundle: ${EXECUTABLE_PATH}"

codesign \
	--force \
	--options runtime \
	--timestamp \
	--entitlements "${ENTITLEMENTS_PATH}" \
	--sign "${IDENTITY}" \
	"${EXECUTABLE_PATH}"

codesign \
	--force \
	--options runtime \
	--timestamp \
	--entitlements "${ENTITLEMENTS_PATH}" \
	--sign "${IDENTITY}" \
	"${APP_PATH}"

codesign --verify --deep --strict --verbose=2 "${APP_PATH}"

rm -f "${SIGNED_ARCHIVE_PATH}" "${NOTARIZED_ARCHIVE_PATH}"
ditto -c -k --keepParent "${APP_PATH}" "${SIGNED_ARCHIVE_PATH}"

xcrun notarytool submit \
	"${SIGNED_ARCHIVE_PATH}" \
	--keychain-profile "${NOTARY_PROFILE}" \
	--wait

xcrun stapler staple "${APP_PATH}"
xcrun stapler validate "${APP_PATH}"
ditto -c -k --keepParent "${APP_PATH}" "${NOTARIZED_ARCHIVE_PATH}"

printf 'สร้าง signed archive: %s\n' "${SIGNED_ARCHIVE_PATH}"
printf 'สร้าง notarized archive: %s\n' "${NOTARIZED_ARCHIVE_PATH}"
