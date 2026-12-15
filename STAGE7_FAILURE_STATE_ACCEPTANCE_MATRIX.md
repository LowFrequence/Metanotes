# MetaNotes Stage 7 Failure-State Acceptance Matrix

วันที่ checkpoint: 2026-12-08
สถานะ: Stage 7 design closed — Swift integration ยังไม่เริ่ม

## Design anchors

- Generate & Verify failure states: `stage7-generate-verify-failure-states-v0-1.html`
- Save / Export failure states: `stage7-save-export-failure-states-v0-1.html`
- Existing normal-path anchors remain unchanged: `stage2g-generate-verify-v0-11.html` และ `stage2h-save-export-v0-3.html`

## Final acceptance matrix

| Area | Trigger / scope | Required user-visible result | Action rule | Result |
|---|---|---|---|---|
| Generate & Verify — blocking | Source blocking, generation failure หรือ output verification failure | Coral `Blocked`, affected checks, one real contextual issue และ recovery copy | `Generate & Verify` disabled; คง Back เดิม | Accepted |
| Generate & Verify — warning | Non-blocking issue ที่ไม่กระทบ raw data fidelity | Orange `Review` specimen และผลกระทบที่อธิบายได้ | Generate ยังเปิดได้ แต่ warning ยังไม่เป็น runtime behavior | Parked, not integrated |
| Generate & Verify — detail level | Issue ที่มี file, clip, row หรือ column context | แสดงเฉพาะ context ที่มีจริง; ไม่เปิด full output table | ไม่สร้างข้อมูลแทน error | Accepted |
| Save / Export — destination | Source/custom folder unavailable หรือไม่ใช่ directory | Coral destination issue, เหตุผลจริง และ `Destination` ที่เลือกใหม่ได้ | Save blocked จน destination ตรวจได้; verified output คงอยู่ | Accepted |
| Save / Export — save failure | Numbers, CSV, automation, write, collision หรือ round-trip failure | `Save failed`, format context เมื่อรู้ได้ และยืนยันว่าไม่มี output ที่ถือว่าสำเร็จ | Retry ได้เมื่อ preflight พร้อม; ห้ามแสดง `Saved` | Accepted |
| Save / Export — partial attempt | สร้าง output บางส่วนหรือ cleanup/rollback ยังยืนยันไม่ได้ | `Save incomplete`, แสดงผลที่ยืนยันได้ และเตือนให้ตรวจ destination | Block Save หาก cleanup ไม่ยืนยัน; ไม่อ้างว่าไฟล์ถูกลบแล้ว | Accepted |
| Multi-format result | เลือก Numbers + CSV | ต้องยืนยันทั้งสอง format ก่อน success | ถ้า format ใดล้มเหลวถือว่า save ยังไม่สำเร็จ | Accepted |
| Recovery navigation | ทุก failure state | ไม่เพิ่ม direct jump ใหม่ใน checkpoint นี้ | ใช้ Back เดิมและ `Destination` เป็น recovery control | Accepted |
| Source fidelity | ทุก state | ไม่แก้ เติม normalize convert หรือคำนวณ source metadata | Failure UI ต้องเป็น read-only ต่อ source values | Accepted |

## Final decisions recorded by this checkpoint

1. Warning ยังคงเป็น parked design specimen จนกว่าจะมี rule และ producer ที่ approve แล้ว; runtime ปัจจุบันยัง blocking-only
2. ไม่เพิ่ม direct navigation ไป Review Files หรือ step navigation ใหม่; ใช้ Back เดิมเพื่อรักษา workflow 6 ส่วน
3. Destination ต้องถูกตรวจให้ใช้ได้ก่อน write; หาก folder เปลี่ยนสภาพระหว่าง write ให้ใช้ destination failure state เดียวกัน
4. Multi-format save ต้องสำเร็จและผ่าน round-trip ครบทุก format จึงแสดง success
5. Verified output คงอยู่หลัง failed save เพื่อให้ retry ได้ โดยไม่ต้อง generate ใหม่
6. หาก cleanup/rollback ยืนยันไม่ได้ ให้ใช้ `Save incomplete` และไม่อ้างว่าไฟล์ถูกลบแล้ว

## Acceptance check

- [x] ทุก failure state มี trigger ที่ระบุได้
- [x] ทุก failure state มี visual anchor
- [x] ทุก blocking state มี action gate
- [x] ทุก state มี recovery path ที่ไม่สร้าง workflow ใหม่
- [x] ไม่มี state ใดแสดง success ก่อน verification ครบ
- [x] Raw metadata fidelity และ locked normal path ยังไม่เปลี่ยน
- [x] แยก warning ที่ยังไม่ integrate ออกจาก runtime behavior แล้ว

## Integration boundary

Stage 7 ปิดที่ design checkpoint นี้เท่านั้น การแก้ `VerificationState`, `OutputSaveState`, typed presentation state, retry behavior หรือ SwiftUI view จะเริ่มใน Stage 8 หลังได้รับ approval ของ `S8-T01`
