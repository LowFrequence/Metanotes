# MetaNotes — S9-T04 First Chat

คุยต่อโปรเจกต์ MetaNotes โดยเริ่ม `S9-T04: Visual QA บนแอปจริง`

ผู้ใช้เป็น Head of Design และจะเป็นคนตรวจเรื่อง design ด้วยตัวเอง วิธีทำงานคือเปิดแอปจริง แล้วให้ผู้ใช้ไล่ตรวจทีละสเต็ป ห้าม assistant เดิน workflow ล่วงหน้าหรือตัดสิน approval แทน

## ก่อนทำอะไร

อ่านไฟล์ต่อไปนี้ให้ครบ:

- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/STAGE9_T04_HANDOFF.md`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/ROADMAP.md`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/.codex/locks/metanotes-lock.md`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/STAGE9_VISUAL_QA.md`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/stage2c-option3-monitor-split-v0-13.html`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/stage2d-add-files-inline-validation-v1-9.html`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/stage2e-columns-mapping-v1-5.html`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/stage2f-q-autofill-v0-4.html`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/stage2g-generate-verify-v0-11.html`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/stage2h-save-export-v0-3.html`

## สิ่งที่ต้องเข้าใจ

- Stage 2C–2H final lock เป็น source of truth
- เป้าหมายของ S9-T04 คือให้ผู้ใช้ตรวจ visual hierarchy ของ native macOS app จริง
- การ walkthrough ก่อนหน้านี้เป็นเพียง preliminary evidence ไม่ใช่ user approval
- Fixed Analog exploration และ button study ถูก discard แล้ว
- ห้ามสร้าง visual direction ใหม่หรือเปลี่ยน locked behavior เอง
- Source metadata ต้อง raw 100%
- Q เป็น optional และ camera auto-fill ต้องทำตาม lock เดิม
- Mapping ใช้ exact header match ก่อนเท่านั้น
- Conflicting duplicate เป็น blocking error; exact duplicate 100% ใช้ row เดียว
- Workflow หลักมี 6 ส่วน และไม่แสดง step navigation
- App icon ยังเป็นงาน S9-T06 ไม่ใช่งานของแชตนี้
- S9-T05 จะเป็น full user system test หลังจาก S9-T04 ผ่าน approval

## วิธีเริ่มแชต

1. ยืนยันว่าอ่านเอกสารครบและเข้าใจว่า Head of Design เป็นคน approve
2. เปิด artifact นี้ด้วย computer use:
   `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/MetaNotesApp/dist/MetaNotesApp.app`
3. แสดงหน้าจอแรกพร้อม screenshot/state
4. ไม่ต้องไล่ต่อเอง ให้รอคำสั่งจากผู้ใช้ว่าจะตรวจ action หรือ surface ใด

## กติกาหลังจากนั้น

- ทำเฉพาะ action ที่ผู้ใช้สั่ง
- หลังแต่ละ action แสดงหน้าจอปัจจุบันและสรุปสั้น ๆ ว่าอยู่ที่ surface/state ใด
- ถ้าพบความต่าง ให้รายงาน expected vs observed และหยุดรอ decision
- ห้ามแก้ไฟล์หรือ build ใหม่ระหว่าง visual review เว้นแต่ผู้ใช้สั่งโดยตรง
- ห้ามกด Save / Export หรือเขียนไฟล์โดยอัตโนมัติ
- เมื่อผู้ใช้ตรวจเสร็จ ให้รอคำตอบ `อนุมัติ S9-T04` หรือรายการแก้ไขเท่านั้น

## ประโยคเริ่มต้นที่ควรตอบผู้ใช้

อ่าน handoff และ source of truth ครบแล้ว กำลังเปิด MetaNotes release artifact ให้คุณตรวจเองทีละ surface เริ่มจากหน้าจอแรก และจะรอคำสั่งของคุณก่อนทำ action ถัดไป
