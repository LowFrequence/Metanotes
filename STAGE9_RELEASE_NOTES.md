# MetaNotes Stage 9 Release Notes

วันที่: 2026-12-14
สถานะ: Internal Use / Open Source release candidate

## ขอบเขตการใช้งาน

รุ่นนี้จัดทำสำหรับใช้งานภายในและเผยแพร่ source code แบบ open source เท่านั้น ไม่ใช่ external distribution package ที่ผ่าน Developer ID signing หรือ notarization

External signing และ notarization เป็น optional future path และไม่ใช่เงื่อนไขของ release candidate นี้

## Artifact ที่ตรวจแล้ว

- Application: `MetaNotesApp/dist/MetaNotesApp.app`
- Platform: macOS arm64
- Bundle identifier: `com.peacestudio.MetaNotesApp`
- Version: `0.1.0` / build `1`
- Build entry point: `MetaNotesApp/Packaging/build-app.sh`
- App icon: `Contents/Resources/MetaNotesApp.icns`
- Icon metadata: `CFBundleIconFile = MetaNotesApp.icns`

## สิ่งที่ยืนยันแล้ว

- Production fixture A/B/I ผ่าน workflow หลักครบถึง Generate & Verify
- ระบบ auto-detect clip/file-name header `Name` โดยไม่ให้ user เลือกเอง
- Source values แสดงเป็น raw `100%`
- Generate & Verify ตรวจพบ `221 / 221` rows และ `32` columns
- Duplicate check เป็น `Ready` และ sort order เป็น `A–Z / roll / clip`
- `swift test` ผ่าน `71/71` tests และ `0 failures`
- Automated regression ครอบคลุม failure mapping, retry policy, output verification, source/template/output collision protection และ save-success gating
- Existing Q06 outputs ไม่ถูก overwrite ระหว่างการตรวจ release candidate
- Current runtime ใช้ CSV-native workflow และ export เป็น CSV เท่านั้น โดยไม่เรียก Numbers หรือ `osascript`
- Approved Option 2 app icon ถูกฝังใน bundle และผู้ใช้ตรวจ fresh `.app` แล้วโดยไม่พบ white background ซ้อนหลัง icon
- S9-T06 ไม่เปลี่ยน workflow, UI geometry หรือ runtime behavior

## Workflow ที่รองรับ

1. Add Files
2. Review Files
3. Columns & Mapping
4. Q & Auto-fill
5. Generate & Verify
6. Save / Export

ไม่มี step navigation ให้ user เห็นใน workflow หลัก

## Known limitations

- Numbers v13.0 compatibility เป็น historical/deferred scope และไม่ใช่ dependency ของ current CSV-native runtime
- Performance baseline ของ Numbers automation เป็น historical evidence จาก scope ก่อนหน้า ไม่ใช่ current release path
- Artifact นี้ยังไม่ใช่ Developer ID signed หรือ notarized และไม่ควรใช้เป็น prebuilt package สำหรับผู้ใช้นอกทีม
- Runtime ปัจจุบันใช้ blocking failure states; warning specimen ยังไม่มี producer ใน runtime
- การตรวจ collision แบบ manual ผ่าน native folder chooser ทำต่อไม่ได้ใน CUA environment นี้ แต่ automated overwrite-protection tests ผ่าน และไม่มีไฟล์ถูกเขียนทับ

## กฎข้อมูลที่ห้ามเปลี่ยน

- Source metadata ต้องคง raw 100% ห้าม edit, fill, normalize, convert หรือคำนวณค่าทดแทน
- Q เป็น optional field
- Mapping ใหม่ใช้ exact header match ก่อนเท่านั้น
- Duplicate ที่ compared value ต่างกันแม้หนึ่งค่าเป็น blocking error; exact match 100% ใช้ row เดียว
- Fixed Analog exploration และ button study ถูก discard แล้ว ไม่ใช่ reference

## หลักฐานอ้างอิง

- `MetaNotesApp/dist/MetaNotesApp.app`
- `STAGE6_COMPATIBILITY_MATRIX.md`
- `STAGE6_KNOWN_LIMITATIONS.md`
- `STAGE6_PERFORMANCE_REPORT.md`
- `STAGE6_RELEASE_READINESS.md`
- `MetaNotesApp/Packaging/Resources/MetaNotesApp-icon-source-transparent.png`
- `MetaNotesApp/Packaging/Resources/MetaNotesApp.icns`
- `.codex/locks/metanotes-lock.md`
