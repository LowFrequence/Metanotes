# MetaNotes Stage 6 Compatibility Matrix

วันที่ตรวจ: 2026-12-08 09:24 +0700

## สรุปสถานะ

| Target | Environment | สถานะ | หลักฐาน |
|---|---|---|---|
| Numbers latest ที่ติดตั้งบนเครื่องนี้ | macOS, `/Applications/Numbers.app`, version 14.5 | ผ่าน | production compatibility spike ผ่านครบ |
| Numbers v13.0 runtime | ต้องใช้ environment ที่รัน v13.0 จริง | Deferred / ไม่อยู่ใน current release scope | ผู้ใช้เลือกไม่ลง VM และไม่ต้องการทดสอบ runtime v13.0 |
| Numbers automation preflight | `/usr/bin/osascript` + Numbers automation | ผ่านบน 14.5 | อ่าน runtime version ได้และควบคุม Numbers ได้ |

## Final Stage 6 Status

| ขอบเขต | สถานะสุดท้าย | ความหมาย |
|---|---|---|
| Raw metadata fidelity และ exact matching | ผ่าน | ค่าจาก source ไม่ถูกแก้ เติม normalize หรือคำนวณ และ duplicate ใช้ exact comparison ตาม lock |
| Numbers 14.5 | ผ่าน | Production และ high-row round-trip ผ่าน พร้อม hash ตรงกัน |
| Numbers v13.0 runtime | Deferred | ไม่ได้ทดสอบ runtime จริงตาม approved decision และห้ามอ้างว่า compatibility ผ่านแล้ว |
| Camera A–Z และ filename patterns | ผ่าน | ครบด้วย regression fixtures; production fixture ปัจจุบันมี A, B และ I |
| Blocking failure states | ผ่านใน data/workflow gate | duplicate, missing header, blank source, malformed filename และ unreadable source block ได้จริง |
| Performance | Baseline / watchpoint | Swift เร็วตามที่วัด; Numbers automation เป็นคอขวด และยังไม่มี threshold ที่ล็อก |
| Actual macOS permission toggle | Controlled simulation only | ไม่ได้เปลี่ยน permission จริงของเครื่อง |
| Distribution readiness | Blocked | ยังไม่มี `.app`, bundle metadata, Developer ID signing และ notarized artifact |
| Stage 2G/2H failure-state visual design | Open design item | normal path ถูก lock แล้ว แต่ visual state ของ blocking warning/failure ยังไม่ถูก approve เพิ่ม |

รายละเอียดข้อจำกัดและผลกระทบอยู่ใน `STAGE6_KNOWN_LIMITATIONS.md`

## Numbers 14.5 — ผ่าน

- Template: `Brief/Shot Log Template.numbers`
- Source fixtures: `Brief/OCF Metadata/*.csv`
- Source rows: 221
- Output rows: 221
- Output columns: 32
- Title: `Shot Notes X Shot Log v4`
- First sorted clip: `A_0030C001_251119_115157_h1I86`
- Last sorted clip: `I004_C014_A001_11200118_C015`
- Expected data SHA-256: `5a7cd41819a7b45a46226580d45c162e151ba30ee2fdf6e1bf9d1b0ee6005f72`
- Exported data SHA-256: `5a7cd41819a7b45a46226580d45c162e151ba30ee2fdf6e1bf9d1b0ee6005f72`
- Round-trip result: `true`
- Test command: `python3 spike/run_numbers_compatibility_spike.py --result-dir <isolated temporary directory>`

## Numbers v13.0 — Deferred

actual Numbers v13.0 runtime test ถูกตัดออกจาก current release scope ตาม approved decision การทดสอบ v14.5 ไม่ถูกนำไปอ้างว่าเป็นผลของ v13.0

สิ่งที่ยังคงเป็นข้อจำกัด:

- compatibility กับ runtime v13.0 ยังไม่ถูกยืนยัน
- หากอนาคตต้อง claim v13.0 compatibility ต้องเปิด scope นี้กลับและทดสอบใน environment จริง

## S6-T02 High-Row-Count QA — ผ่าน

- Runtime: Numbers 14.5
- Template: `Brief/Shot Log Template.numbers`
- Fixture: production metadata 221 แถว ทำซ้ำ 5 รอบโดยเติม suffix ที่ไม่ซ้ำและยัง parse ได้
- Expected output rows: 1,105
- Expected output columns: 32
- Numbers inspection: 1,107 rows รวม title/header และ 32 columns
- Title: `Shot Notes X Shot Log v4`
- First sorted clip: `A_0030C001_251119_115157_h1I86_HR01`
- Last sorted clip: `I004_C014_A001_11200118_C015_HR05`
- Expected data SHA-256: `e56f9df7f5b3f7c2dc2b69c57654a6029e5757a9c9a68aed2557fbb3182cb7dc`
- Exported data SHA-256: `e56f9df7f5b3f7c2dc2b69c57654a6029e5757a9c9a68aed2557fbb3182cb7dc`
- Round-trip result: `true`
- Evidence: `spike/results/s6-t02-high-row-count/metanotes-s6-t02-high-row-count-report.json`
- Regression suite: `swift test` ผ่าน 47 tests, 0 failures

## S6-T03 Camera and Filename Pattern QA — ผ่าน

- Camera coverage: `A` ถึง `Z` ครบทุกตัวอักษรด้วย synthetic parser fixtures
- Filename patterns: `A_0031C001`, `I003_C001` และชื่อที่มี suffix หลัง clip
- Sort order: camera letter → roll number ก่อน `C` → clip number หลัง `C`
- Raw value preservation: ชื่อคลิปต้นฉบับยังคงเดิมหลัง parse และ sort
- Regression suite: `swift test` ผ่าน 49 tests, 0 failures
- Production fixture note: metadata production ปัจจุบันมี camera `A`, `B`, `I`; ตัวอักษรอื่นตรวจผ่าน synthetic fixtures เพื่อครอบคลุมช่วง A–Z

## S6-T04 Failure-State QA — ผ่าน

- Conflicting duplicate: ถ้าค่า compared ต่างกันแม้หนึ่งค่า ระบบสร้าง blocking issue, mark ทุกไฟล์ที่เกี่ยวข้องเป็น blocked และหยุด review gate
- Exact duplicate: ถ้าค่า compared ตรงกัน 100% ระบบ deduplicate เหลือ row เดียวและไม่สร้าง blocking issue
- Missing clip/file-name header: สร้าง blocking issue และหยุด review gate
- Blank source: ทั้งไฟล์ CSV ว่างและ row ที่ clip/file name ว่างถูก block พร้อมข้อความอธิบาย
- Malformed filename: สร้าง blocking issue จาก parse failure และไม่ให้ผ่าน review
- Unreadable source file: สร้าง blocking issue พร้อมชื่อไฟล์และ mark ไฟล์เป็น blocked
- Regression suite: `swift test` ผ่าน 53 tests, 0 failures
- Scope boundary: Numbers automation permission และ Numbers ไม่ติดตั้งยังอยู่ใน S6-T05

## S6-T05 Numbers Environment Failure QA — ผ่าน

- Current environment: Numbers 14.5 และ `/usr/bin/osascript` พร้อมใช้งาน; normal read/write tests ผ่าน
- Missing Numbers simulation: preflight ไม่ผ่านทันทีเมื่อ Numbers dependency ไม่พร้อม
- Missing `osascript` simulation: preflight ไม่ผ่านทันทีเมื่อ automation executable ไม่พร้อม
- Permission simulation: ข้อความ Apple Events เช่น `Not authorized to send Apple events to Numbers.` ถูกแปลงเป็น remediation ที่ชี้ไปยัง System Settings > Privacy & Security > Automation
- Boundary consistency: reader, Numbers table writer และ CSV exporter ใช้ข้อความ remediation เดียวกัน
- Regression suite: `swift test` ผ่าน 55 tests, 0 failures
- Limitation: ไม่ได้เปลี่ยน permission จริงของเครื่อง; controlled simulation ใช้ยืนยัน deterministic failure path โดยไม่รบกวน environment ของผู้ใช้

## S6-T06 Performance QA — ผ่านเป็น baseline

- Swift production import/validation, 221 rows: `0.074 s` test body
- Swift high-row validation, 1,105 rows: `0.161 s` test body
- Numbers 14.5 production spike, 221 rows: `42.70 s` full process wall time
- Numbers 14.5 high-row fixture, 1,105 rows: `208.346 s` write/save/CSV export และ `1.795 s` round-trip/inspection
- Correctness: ทั้ง production และ high-row workload round-trip ผ่านและ hash ตรงกัน
- Watchpoint: Numbers automation write/export เป็น bottleneck หลักและ workload 1,105 แถวใช้ประมาณ 3.5 นาที
- Threshold: ยังไม่มี performance threshold ที่ล็อกไว้ จึงบันทึกเป็น baseline และ watchpoint ไม่ใช่ failure
- Evidence: `STAGE6_PERFORMANCE_REPORT.md`

## S6-T08 Closure

- Known limitations ถูกแยกเป็นเอกสารอ้างอิงถาวรใน `STAGE6_KNOWN_LIMITATIONS.md`
- Compatibility matrix ฉบับนี้สรุปสถานะสุดท้ายของ Stage 6 แล้ว
- Final regression rerun: `swift test --skip-build` ผ่าน 56 tests, 0 failures; timing ที่พิมพ์จาก high-row validation ในรอบนี้คือ `0.170 s` และไม่แทนที่ dedicated S6-T06 baseline `0.161 s`
- Stage 6 ปิดตาม scope ที่อนุมัติแล้ว; การแจกจ่ายจริงยังไม่ผ่านจนกว่าจะทำ packaging, Developer ID signing และ notarization ครบ
