# MetaNotes S7-T03 Save / Export Failure-State Spec

วันที่ออกแบบ: 2026-12-08
สถานะ: Accepted design anchor — S7-T04 final checkpoint; Swift integration ยังไม่เริ่ม

## Design boundary

- ใช้ `stage2h-save-export-v0-3.html` เป็น shell และ visual source of truth
- คง verified output, format selection, `Destination`, normal `Save` และ `Saved` path เดิม
- ไม่แสดงรายละเอียดภายใน Numbers automation หรือ full output table
- Failure ของ Save / Export เป็น blocking ทั้งหมดจนกว่าจะมีหลักฐานว่า requested outputs ผ่าน round-trip ครบ
- ใช้ coral สำหรับ failure และ orange สำหรับ destination/recovery action; ไม่ใช้ green กับ output ที่ยังไม่ยืนยัน

## State A — Destination unavailable

### Trigger

- source folder ไม่มีอยู่แล้ว
- custom destination ไม่พบหรือไม่ใช่ directory
- destination access ไม่พร้อมก่อนเริ่ม write

### ข้อมูลที่ user ต้องเห็น

1. State label ที่บอกว่า destination มีปัญหา
2. เหตุผลสั้น ๆ จาก error จริง เช่น folder not found หรือ source folder unavailable
3. Destination control ที่ยังเห็นชัดและพร้อมให้เลือกใหม่
4. ข้อความว่า output ยังไม่ถูกบันทึก

### Action ที่เสนอ

- Save ถูก block จนกว่าจะมี destination ที่ตรวจได้
- `Destination` เป็น recovery action หลัก
- หลังเลือก destination ใหม่ กลับสู่ ready state โดยไม่ล้าง verified output

## State B — Save failed

### Trigger

- Numbers write ล้มเหลว
- CSV export ล้มเหลว
- round-trip validation ไม่ผ่าน
- file write หรือ automation error หลังเริ่ม save
- output path ชนกับ existing file หรือ protected input

### ข้อมูลที่ user ต้องเห็น

1. State label `Save failed`
2. Format ที่เกี่ยวข้อง ถ้าระบุได้ เช่น Numbers หรือ CSV
3. Error message ที่ normalize แล้วและยังรักษา context สำคัญ
4. ข้อความยืนยันว่าไม่มี output ที่ถือว่าสำเร็จ จนกว่าจะตรวจครบ

### Action ที่เสนอ

- Save กลับมา retry ได้เมื่อ destination และ preflight พร้อม
- `Destination` ยังคงใช้เปลี่ยน folder ได้
- ห้ามแสดง `Saved` หรือ green success หลัง failure

## State C — Partial-save attempt

### Trigger

- save attempt หยุดหลังสร้าง output อย่างน้อยหนึ่งรายการ
- cleanup/rollback สำเร็จหรือยังยืนยันไม่ได้

### ข้อมูลที่ user ต้องเห็น

1. State label `Save incomplete`
2. Requested formats และผลที่ยืนยันได้ของแต่ละ format
3. ข้อความที่ไม่อ้างว่าไฟล์ถูกลบแล้ว ถ้ายังไม่มีหลักฐาน cleanup สำเร็จ
4. คำแนะนำให้ตรวจ destination ก่อน retry

### Action ที่เสนอ

- ถ้า cleanup ยืนยันสำเร็จ: กลับ ready และ retry ได้
- ถ้า cleanup ไม่สำเร็จหรือไม่ทราบผล: block Save ชั่วคราว และให้เลือก/ตรวจ destination ก่อน
- ไม่ใช้คำว่า `Saved` กับ multi-format attempt ที่ไม่ผ่านครบทุก format

## สิ่งที่ต้อง approve ใน S7-T04

- จะทำ destination preflight ก่อนเปิด Save หรือจะแสดง error หลัง user กด Save
- ระดับ format-level detail ที่ควรแสดงใน multi-format failure
- จะ expose ผล cleanup/rollback ให้ user เห็นหรือใช้ข้อความรวมแบบเดียว
- หลัง failed save จะคง verified output ไว้เพื่อ retry หรือบังคับกลับไป Generate & Verify

Preview artifact: `stage7-save-export-failure-states-v0-1.html`
