# MetaNotes — S9-T04 Visual QA Handoff

อัปเดต: 2026-12-09
สถานะ: รอ Head of Design ตรวจและ approve ด้วยตัวเอง

## เป้าหมาย

ตรวจหน้าตาและ visual hierarchy ของ MetaNotes บน `.app` จริงทีละ workflow โดยให้ผู้ใช้เป็นคนตัดสินใจเรื่อง design เอง ผลของการตรวจนี้จะเป็น gate ก่อน S9-T05 และก่อนทำ app icon ใน S9-T06

การตรวจอัตโนมัติ/การ walkthrough เบื้องต้นที่บันทึกไว้ก่อนหน้านี้ไม่ถือเป็น design approval แทนผู้ใช้

## Artifact ที่ต้องเปิด

- Application: `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/MetaNotesApp/dist/MetaNotesApp.app`
- Platform: macOS arm64
- Scope: Internal Use / Open Source release candidate

## Source of Truth

ใช้ final HTML anchors และ lock เดิมเท่านั้น:

- `stage2c-option3-monitor-split-v0-13.html` — Add Files / Review Files
- `stage2d-add-files-inline-validation-v1-9.html` — Review Files validation
- `stage2e-columns-mapping-v1-5.html` — Columns & Mapping
- `stage2f-q-autofill-v0-4.html` — Q & Auto-fill
- `stage2g-generate-verify-v0-11.html` — Generate & Verify
- `stage2h-save-export-v0-3.html` — Save / Export
- `.codex/locks/metanotes-lock.md` — durable behavior and design decisions

ห้ามใช้ Fixed Analog exploration หรือ button study เป็น reference

## วิธีทำงานในแชตใหม่

1. อ่านไฟล์ handoff นี้, `ROADMAP.md`, `.codex/locks/metanotes-lock.md`, `STAGE9_VISUAL_QA.md` และ final HTML anchors ก่อนทำอะไร
2. เปิด `.app` จริงด้วย computer use และแสดงหน้าจอแรกให้ผู้ใช้ดู
3. รอให้ Head of Design บอกว่าจะตรวจอะไรหรือให้กดปุ่มใด
4. ทำเฉพาะ action ที่ผู้ใช้สั่งทีละขั้น ห้ามเดิน workflow ล่วงหน้าเอง
5. หลังแต่ละ action ต้องแสดง state/screenshot ปัจจุบัน แล้วรอคำสั่งถัดไป
6. ถ้าผู้ใช้ชี้ความแตกต่าง ให้บันทึก screen, expected anchor, observed result และ severity ก่อนเสนอทางเลือก
7. ห้ามแก้โค้ด, ปรับ visual, เปลี่ยน behavior หรือสร้าง icon ระหว่าง S9-T04 โดยไม่ได้รับคำสั่งแยก

## ลำดับ surface ที่ให้ผู้ใช้ตรวจ

ตรวจตามลำดับนี้ เว้นแต่ผู้ใช้จะขอเปลี่ยน:

1. Add Files
2. Review Files
3. Columns & Mapping
4. Q & Auto-fill
5. Generate & Verify
6. Save / Export

จุดที่ควรดูในแต่ละ surface:

- shell, window size, dark chrome และ title
- visual hierarchy, typography, spacing, contrast และ alignment
- placement ของ primary / secondary action
- empty, gated, loading, ready และ passed state ที่มีอยู่จริง
- ความต่อเนื่องของ layout ระหว่างการกด Back และ Continue
- การไม่มี step navigation ที่ผู้ใช้มองเห็น

## Behavior ที่ต้องคงไว้ระหว่างการตรวจ

- Source metadata ต้อง raw 100%
- Q เป็น optional
- Auto-fill ต้องทำตาม lock เดิม
- Mapping ใช้ exact header match ก่อนเท่านั้น
- Duplicate ที่ compared value ต่างกันแม้หนึ่งค่าเป็น blocking error
- Exact duplicate 100% ใช้ row เดียว
- Workflow มี 6 ส่วน และไม่แสดง step navigation

## ขอบเขตความปลอดภัย

- ค่าเริ่มต้นคือไม่กด Save / Export และไม่สร้างหรือเขียนทับไฟล์
- ถ้าผู้ใช้ต้องการทดสอบการ save จริง ให้ยืนยันปลายทางและ scope ก่อนดำเนินการ
- App icon ยังไม่ใช่ส่วนของ S9-T04; งานนี้อยู่ใน S9-T06 หลัง user-led review
- S9-T05 เป็น full user system test แยกต่างหากหลังจากผู้ใช้ approve ผล design review ของ S9-T04

## Acceptance ของ S9-T04

S9-T04 จะถือว่าเสร็จเมื่อ Head of Design ตรวจหน้าจอจริงครบตามที่ต้องการ และตอบอย่างใดอย่างหนึ่ง:

- `อนุมัติ S9-T04` — visual QA ผ่าน ไป S9-T05 ได้
- ระบุรายการแก้ไข — หยุดที่ S9-T04 และบันทึก issue ก่อนแก้

ห้ามสรุป approval แทนผู้ใช้จากการตรวจของ assistant
