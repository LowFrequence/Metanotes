# MetaNotes Stage 6 Known Limitations

วันที่สรุป: 2026-12-08

เอกสารนี้เป็นรายการข้อจำกัดที่ทราบหลัง S6-T01 ถึง S6-T08 โดยแยกข้อจำกัดของหลักฐานออกจาก blocker ที่ต้องทำก่อนแจกจ่ายจริง ไม่ได้เปลี่ยน behavior ที่ถูก lock ไว้

หมายเหตุสำหรับ release candidate ปัจจุบัน: เอกสารนี้เป็นบันทึกข้อจำกัดของ Stage 6 ตามเวลาที่สรุปไว้ ส่วนสถานะล่าสุดสำหรับการใช้งาน Internal Use / Open Source ให้ยึด `STAGE9_RELEASE_NOTES.md` และ `STAGE9_OPERATOR_HANDOFF.md` เป็นหลัก โดยเฉพาะข้อจำกัดของ runtime failure state และ packaging

## 1. Numbers v13.0 runtime ยังไม่ถูกยืนยัน

- Environment ปัจจุบันมี Numbers 14.5 เท่านั้น
- v13-origin template ผ่านการอ่าน เขียน และ round-trip บน Numbers 14.5 แล้ว
- actual Numbers v13.0 runtime test ถูก discard จาก current release scope ตาม approved decision และไม่มี VM
- ห้ามอ้างผล Numbers 14.5 เป็นหลักฐานว่า runtime v13.0 ผ่าน
- หากต้อง claim compatibility กับ v13.0 ในอนาคต ต้องเปิด scope ใหม่และทดสอบบน runtime v13.0 จริง

หลักฐาน: `STAGE6_COMPATIBILITY_MATRIX.md`

## 2. Numbers automation เป็น performance watchpoint

- Production workload 221 rows ใช้เวลาประมาณ `42.70 s` ใน Numbers 14.5
- High-row workload 1,105 rows ใช้เวลา `208.346 s` สำหรับ write/save/CSV export
- Swift import/validation ใช้เวลาต่ำกว่ามากเมื่อเทียบกับ native Numbers automation
- ยังไม่มี performance threshold ที่ผู้ใช้อนุมัติ จึงจัดเป็น baseline/watchpoint ไม่ใช่ failure
- การเพิ่ม optimization หรือเปลี่ยน export architecture ต้องเปิด task ใหม่และวัดผลเทียบกับ baseline เดิม

หลักฐาน: `STAGE6_PERFORMANCE_REPORT.md`

## 3. Permission failure ทดสอบด้วย controlled simulation

- ระบบมี preflight และข้อความ remediation สำหรับ Numbers หาย, `osascript` หาย และ Apple Events permission ไม่พร้อม
- test suite ยืนยัน deterministic failure path และ boundary consistency แล้ว
- ไม่ได้ปิด/เปิด macOS Automation permission จริงของเครื่อง เพื่อไม่เปลี่ยน environment ของผู้ใช้โดยไม่จำเป็น
- ดังนั้นหลักฐานในส่วนนี้ยืนยัน behavior ของ error handling แต่ไม่ใช่รายงานการเปลี่ยน permission จริงบนเครื่อง

หลักฐาน: `STAGE6_COMPATIBILITY_MATRIX.md`

## 4. Distribution artifact ยังไม่พร้อมแจกจ่าย

สิ่งที่ยังขาดหรือยังไม่ผ่าน:

- `.app` bundle พร้อม `Info.plist`
- entitlements ที่ตรวจสอบแล้ว
- Developer ID Application signing identity
- signed archive/zip สำหรับส่ง notarization
- notarization และ stapling ที่ตรวจสอบผ่านด้วย Gatekeeper

สิ่งที่ตรวจแล้วใน S6-T07 เป็น release binary arm64 แบบ ad-hoc signature; local `codesign --verify --strict` ผ่าน แต่ `spctl --assess --type execute` ยังปฏิเสธ จึงยังห้ามเรียกว่าแจกจ่ายได้หรือ notarization-ready

หลักฐาน: `STAGE6_RELEASE_READINESS.md`

## 5. Failure-state visual design บางส่วนยังเปิดอยู่

- Stage 2G normal path ถูก lock ที่ `stage2g-generate-verify-v0-11.html`
- Stage 2H normal save path ถูก lock ที่ `stage2h-save-export-v0-3.html`
- blocking error / warning state ของ Generate & Verify ยังเป็น open design item
- warning / failure state ของ folder access, save error และ partial save ยังเป็น open design item
- S6-T04 และ S6-T05 ยืนยัน data/workflow gate และ remediation behavior แล้ว แต่ไม่ได้สร้าง visual direction ใหม่แทน design approval

ข้อจำกัดนี้ต้องแก้ด้วย design checkpoint ที่ผู้ใช้ approve ก่อนจึงค่อยเพิ่ม UI behavior หรือขยาย export integration

## 6. สิ่งที่ไม่ถือเป็นข้อจำกัด

- Fixed Analog exploration และ button study ถูก discard แล้ว และไม่ใช่ source of truth
- source metadata ยังคง raw 100% ตาม lock
- Q ยังคงเป็น optional field และ auto-fill ทำตามกฎเดิม
- mapping ใช้ exact header match ก่อนเท่านั้น
- duplicate ที่ compared value ต่างกันแม้หนึ่งค่าถูก block; exact match 100% deduplicate เหลือ row เดียว

## สถานะปิด Stage 6

Stage 6 ปิดตาม scope ที่อนุมัติแล้ว โดยมีข้อจำกัดและ blocker ข้างต้นบันทึกไว้ชัดเจน งานแจกจ่ายจริงยังไม่ถือว่าเสร็จ และต้องกำหนด task ใหม่สำหรับ packaging/signing/notarization หรือ failure-state visual design ก่อนเริ่มทำต่อ
