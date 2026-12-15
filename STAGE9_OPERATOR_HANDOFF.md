# MetaNotes Stage 9 Operator Handoff

วันที่: 2026-12-14
กลุ่มผู้ใช้: ทีมภายในบนเครื่อง macOS ที่ trusted

## ก่อนเริ่มงาน

- ใช้ artifact จาก `MetaNotesApp/dist/MetaNotesApp.app`
- ใช้ authoritative runtime template ที่ bundle ไว้ในแอป: `Brief/Shot Log Template/Shot Log Template.csv`
- เตรียม source metadata CSV จาก production โดยไม่แก้ค่าในไฟล์ก่อนนำเข้า

## ขั้นตอนใช้งานปกติ

1. เปิด MetaNotes แล้วเพิ่ม source CSV ทั้งชุดที่ต้องการรวม
2. ตรวจ Review Files ให้ทุกไฟล์เป็น `passed`
3. ตรวจ Columns & Mapping และตรวจ mapping ที่ auto-detect จาก exact header
4. ตรวจ Q ถ้าต้องการใช้; ถ้าไม่ใช้ให้เว้นว่างได้
5. กด Generate & Verify และตรวจ raw `100%`, row count, columns, duplicate และ sort order
6. ตรวจว่า output format เป็น CSV ตาม current release
7. กด `DESTINATION` เลือกไฟล์ปลายทางที่ไม่ชนกับ source, template หรือ output เดิม
8. รอผล round-trip verification ก่อนถือว่างานเสร็จ

## กฎการเลือกไฟล์และ mapping

- Clip/file name ต้องใช้ header `Name` ที่ระบบตรวจพบแบบ exact match
- ระบบเทียบทุก column ที่มี header ตรงกัน ยกเว้น clip/file name
- ห้ามกรอกหรือแก้ source-derived value เพื่อให้ผ่าน validation
- ถ้า duplicate clip มี compared value ต่างกันแม้เพียงหนึ่งค่า ให้หยุดแก้ source ก่อน
- ถ้า duplicate exact match 100% ระบบใช้ row เดียว

## เมื่อระบบ block งาน

### Review Files ไม่ผ่าน

ตรวจชื่อไฟล์, header `Name`, ค่า clip ที่ว่าง, filename pattern, duplicate ที่ขัดแย้ง และสิทธิ์อ่านไฟล์ แล้วแก้ที่ source ก่อนนำเข้าใหม่

### Columns & Mapping ไปต่อไม่ได้

ตรวจว่า bundled CSV template ถูกโหลดแล้ว และทุก output column ที่ไม่ตรง exact header ได้รับ source mapping อย่างชัดเจน

### Generate & Verify ไปต่อไม่ได้

อ่าน check ที่เป็น blocking และ issue ที่แสดง จากนั้นย้อนกลับไปแก้ source หรือ mapping แล้ว generate ใหม่ ห้ามข้าม gate

### Save / Export ล้มเหลว

เลือกปลายทางใหม่ที่เขียนได้และไม่มีไฟล์ชื่อเดียวกัน ห้ามกดทับ source, template หรือ output เดิม หากเลือกหลาย format ให้ถือว่างานยังไม่สำเร็จจนทุก format ผ่าน round-trip verification

ไม่ควรใช้ไฟล์ใด ๆ ที่ยังไม่มีสถานะ Saved ที่ยืนยันแล้ว

## สิ่งที่ต้องรายงานเมื่อส่งต่อ

- ชื่อ source files ที่ใช้
- ชื่อ output files และโฟลเดอร์ปลายทาง
- Q ที่ใช้หรือระบุว่าเว้นว่าง
- ผล row count, columns, duplicate และ sort order จาก Generate & Verify
- format ที่บันทึกสำเร็จ
- error message เต็มถ้ามี failure

## ข้อจำกัดที่ต้องแจ้งทีม

- รุ่นนี้เป็น Internal Use / Open Source release candidate ไม่ใช่ notarized external package
- Numbers v13.0 compatibility เป็น historical/deferred scope และไม่ใช่ dependency ของ current runtime
- Current runtime ใช้ CSV-native processing และไม่เรียก Numbers หรือ `osascript`
- หาก output ชนกับ source, template หรือไฟล์เดิม ระบบจะ block และต้องเลือกปลายทางใหม่

## หลักฐานและการตรวจซ้ำ

- Release notes: `STAGE9_RELEASE_NOTES.md`
- Compatibility: `STAGE6_COMPATIBILITY_MATRIX.md`
- Known limitations: `STAGE6_KNOWN_LIMITATIONS.md` และ release notes ฉบับนี้
- Packaging boundary: `MetaNotesApp/PACKAGING_BOUNDARY.md`
- Build workflow: `MetaNotesApp/PACKAGING_RELEASE_WORKFLOW.md`
- App icon: `MetaNotesApp/Packaging/Resources/MetaNotesApp.icns`
- Regression command: `cd MetaNotesApp && swift test`
