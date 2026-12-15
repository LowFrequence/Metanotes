# MetaNotes S7-T02 Generate & Verify Failure-State Spec

วันที่ออกแบบ: 2026-12-08
สถานะ: Accepted design anchor — S7-T04 final checkpoint; Swift integration ยังไม่เริ่ม

## Design boundary

- ใช้ `stage2g-generate-verify-v0-11.html` เป็น shell และ visual source of truth
- ไม่เปลี่ยน output summary, Rows / Columns hierarchy, verification report หรือ normal `Generate & Verify` → `Continue` path
- ไม่แสดง full output table และไม่เพิ่ม visible step navigation
- ใช้ coral เฉพาะ blocking error และ orange เป็น functional warning/review accent

## Blocking state — `Blocked`

### เมื่อใช้

- source validation มี blocking issue
- output generation ล้มเหลว
- output verification ไม่ผ่าน เช่น row coverage, mapping, duplicate output หรือ column count mismatch

### ข้อมูลที่ user ต้องเห็น

1. State label: `Blocked`
2. Check rows ที่เกี่ยวข้อง พร้อมสถานะ `Blocked` หรือ `Not checked`
3. เหตุผลหลักหนึ่งรายการใน message card
4. Context ที่มีอยู่จริง เช่น filename, clip name, row หรือ column; ไม่สร้าง context ที่ไม่มีใน error
5. ข้อความ recovery แบบสั้นว่าให้แก้ issue ในขั้นก่อนหน้า

### Action behavior ที่เสนอ

- `Generate & Verify` disabled จนกว่า blocking issue จะหาย
- คง `Back` ที่มีอยู่เดิมไว้ก่อน ไม่เพิ่ม direct navigation จนกว่าจะ approve ใน S7-T04
- ไม่ใช้คำว่า `Passed`, `Verified` หรือ `Ready for Save / Export` ใน state นี้

## Warning state — `Review`

### ขอบเขต

นี่เป็น non-blocking proposal สำหรับ issue ที่ไม่ทำให้ข้อมูลผิดและไม่ขัดกับ locked raw-data rules ปัจจุบันยังไม่มี Swift engine ที่สร้าง warning จึงยังห้าม integrate หรือ claim ว่าเป็น runtime behavior แล้ว

### ข้อมูลที่ user ต้องเห็น

1. State label: `Review`
2. Check row ที่ต้องทบทวน พร้อม orange accent
3. Message card ที่บอกว่าเป็น review note ไม่ใช่ blocking error
4. ผลกระทบต่อการ generate อย่างชัดเจน

### Action behavior ที่เสนอ

- `Generate & Verify` ยังคง enabled
- หลัง generate สำเร็จเท่านั้นจึงเปลี่ยนเป็น `Continue`
- warning ไม่ควรเปลี่ยน source metadata หรือเติมค่าใด ๆ ให้ output

## สิ่งที่ยังต้อง approve ใน S7-T04

- จะอนุญาต warning ใน product scope หรือคงระบบเป็น blocking-only
- จะเพิ่ม direct recovery action ไป Review Files หรือคง Back แบบ step-by-step
- ระดับ context สูงสุดที่แสดงใน output verification issue โดยไม่เปิด full table
- copy และ recovery เมื่อ cleanup ของ failed save attempt ทำได้ไม่ครบ ซึ่งจะต่อเนื่องกับ S7-T03

Preview artifact: `stage7-generate-verify-failure-states-v0-1.html`
