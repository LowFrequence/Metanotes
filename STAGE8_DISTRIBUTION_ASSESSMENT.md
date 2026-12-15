# Stage 8 Distribution Assessment

วันที่ตรวจ: 2026-12-08

สถานะ: Stage 8 ปิดตาม Internal Use / Open Source scope; external signing/notarization ถูก defer เป็น optional future path

## Artifact ที่ตรวจ

- Path: `MetaNotesApp/dist/MetaNotesApp.app`
- Executable: `Contents/MacOS/MetaNotesApp`
- Architecture: arm64
- Bundle identifier: `com.peacestudio.MetaNotesApp`
- Minimum macOS: `13.0`
- Version: `0.1.0` / build `1`

## ผลตรวจสอบ

| Check | Result | Evidence |
|---|---|---|
| App bundle structure | ผ่าน | มี `Contents/MacOS/MetaNotesApp`, `Contents/Info.plist` และ `Contents/Resources` |
| Local launch smoke check | ผ่าน | executable ทำงานต่อเนื่อง 3 วินาทีใน S8-T04 |
| `Info.plist` validity | ผ่าน | `plutil -lint dist/MetaNotesApp.app/Contents/Info.plist` |
| Architecture | ผ่าน | `file` รายงาน Mach-O arm64 |
| Code signature verification | ไม่ผ่าน | `codesign --verify --deep --strict` แจ้งว่า signature ระบุ resources แต่ bundle ไม่มี resource seal ที่สอดคล้อง |
| Gatekeeper assessment | ไม่ผ่าน | `spctl --assess --type execute --verbose=4` exit code `1` ด้วยเหตุผลเดียวกัน |
| Notarization ticket | ไม่ผ่าน | `xcrun stapler validate` exit code `65`: ไม่มี ticket stapled |
| Signing identity | Blocked | keychain มีเพียง `Apple Development: pw.deel@gmail.com (YZ67HVM4RY)` |
| Notarization credential | Blocked | ยังไม่มี `NOTARY_PROFILE` ที่ยืนยันได้ |

## การตีความ

- artifact นี้เป็น local arm64 build ที่ launch ได้ และเพียงพอสำหรับ internal use บนเครื่องที่ trusted; ยังไม่ใช่ external distribution-ready artifact
- `codesign --display` ระบุ `adhoc,linker-signed`, `TeamIdentifier=not set` และ `Info.plist=not bound`
- ไม่สามารถอ้างว่าเป็น Developer ID signed, Gatekeeper-approved หรือ notarized ได้
- S8-T05 workflow ถูกทำให้หยุดก่อน signing เมื่อไม่มี Developer ID และหยุดก่อน notarization เมื่อไม่มี `NOTARY_PROFILE`

## ข้อจำกัดสำหรับ internal use

- หากแจก prebuilt `.app` ให้เครื่องอื่นโดยไม่ sign/notarize ผู้ใช้อาจพบ Gatekeeper warning หรือถูกปฏิเสธ
- การแจก source ให้ผู้ใช้ build เองยังอยู่ใน scope ของ Open Source และไม่ต้องพึ่ง Developer ID ของผู้แจก

## Optional future path สำหรับ external distribution

1. ต้องมี `Developer ID Application` certificate พร้อม private key ใน keychain
2. ต้องมี Apple Developer Team ID และสิทธิ์ distribution ที่เกี่ยวข้อง
3. ต้องสร้างและยืนยัน Keychain profile สำหรับ `xcrun notarytool`
4. ต้องรัน `Packaging/release.sh` ใหม่หลัง credential พร้อม
5. ต้องรัน assessment นี้ซ้ำบน signed และ notarized artifact ก่อนเริ่ม release-candidate handoff

## สถานะ Stage 8

S8-T01 ถึง S8-T06 เสร็จตาม Internal Use / Open Source scope: failure-state integration, regression coverage, packaging boundary, `.app` assembly, release workflow และ Gatekeeper assessment ครบถ้วนแล้ว ผล signing/notarization ที่ไม่ผ่านเป็นข้อจำกัดของ optional external distribution path ไม่ใช่ blocker ของ internal use และไม่ใช่ behavior หรือ build failure ของ MetaNotes
