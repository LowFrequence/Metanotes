# MetaNotes Stage 6 Release Readiness

วันที่ตรวจ: 2026-12-08
Platform: macOS arm64
Xcode: 26.3 (Build 17C529)

## Results

| Check | Result | Evidence |
|---|---|---|
| Release build | ผ่าน | `swift build -c release` |
| Release artifact | ผ่านระดับ binary | `.build/arm64-apple-macosx/release/MetaNotesApp` เป็น Mach-O arm64 |
| Code signature | ไม่พร้อมแจกจ่าย | linker-signed ad-hoc, `TeamIdentifier=not set` |
| Local signature verification | ผ่านระดับไฟล์ | `codesign --verify --strict` ผ่าน |
| Gatekeeper assessment | ไม่ผ่าน | `spctl --assess --type execute` ปฏิเสธ binary |
| App bundle | ขาด | ไม่พบ `MetaNotesApp.app` |
| Bundle metadata | ขาด | ไม่พบ `Info.plist` หรือ entitlements |
| Developer ID identity | ขาด | keychain พบเฉพาะ Apple Development identity |
| Notary tool | พร้อมใช้งาน | `xcrun notarytool` มีอยู่ แต่ยังไม่มี artifact/credentials สำหรับ submit |

Binary SHA-256:

`2ba73241e080d75773863cce841623fe058ab75fb8be7d6563353fe07eedcf73`

## Conclusion

S6-T07 ตรวจครบตามสภาพ repository แล้ว แต่ MetaNotes ยังไม่พร้อมแจกจ่ายหรือ notarize จริง การมี ad-hoc signature ไม่ถือเป็น Developer ID signing และไม่ถือว่า notarization-ready

## Required Before Distribution

1. สร้าง `.app` bundle พร้อม `Info.plist` และ metadata ที่จำเป็น
2. กำหนด entitlements ตามความสามารถของแอป
3. ใช้ Developer ID Application identity สำหรับ distribution signing
4. archive/zip artifact ที่ signed แล้วส่งผ่าน `notarytool`
5. staple notarization ticket และตรวจซ้ำด้วย `spctl`

ไม่มีการ submit หรือเปลี่ยนแปลง Apple account, keychain identity หรือ macOS security settings ใน checkpoint นี้
