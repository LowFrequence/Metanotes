# MetaNotes — First Prompt for New Stage 2 Chat

คุยต่อโปรเจกต์ MetaNotes โดยเริ่มที่ Stage 2: UI Design in HTML

ก่อนทำอะไร ให้อ่านไฟล์ต่อไปนี้ให้ครบ:

- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/STAGE2_HANDOFF.md`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/ROADMAP.md`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/.codex/locks/metanotes-lock.md`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/Brief/Metanotes_Brief1.txt`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/Brief/Shot Log Template.numbers`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/Brief/For Shot Notes/GSK Shot Log Q05.numbers`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/Brief/For Shot Notes/GSK Shot Log Q05.csv`
- CSV ทุกไฟล์ใน `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/Brief/OCF Metadata/`

สิ่งที่ต้องเข้าใจให้ชัด:

- Stage 2 ถูก reset กลับไปเริ่มต้นใหม่
- prototype HTML และ visual direction ที่ assistant เคยสร้างก่อนหน้านี้ถูก discard แล้ว และห้ามนำกลับมาใช้เป็น reference
- เราเป็น Head of Design และจะเป็นคนตั้งต้น visual direction, design language, layout และ interaction direction เอง
- ห้ามสร้าง HTML, CSS, mockup, screenshot หรือเสนอ visual direction ของ assistant ก่อนที่เราจะกำหนดทิศทางและอนุมัติให้เริ่ม
- UI ต้องทำเป็น HTML ให้เสร็จและได้รับการ approve ก่อนเริ่ม integrate เป็น Swift
- ห้ามเปลี่ยน locked data behavior: VFX template, title row, sorting, duplicate blocking, camera A–Z, raw-value fidelity และ Q auto-fill

หลังอ่านเสร็จ ให้ตอบกลับแค่สิ่งต่อไปนี้ก่อน:

1. สรุปความเข้าใจของ MetaNotes และเป้าหมายของ Stage 2
2. ยืนยันว่า Stage 2 reset แล้วและไม่มี design prototype ที่ต้องรักษาไว้
3. สรุป constraints ที่ design ต้องรองรับ
4. บอกว่าต้องการ design direction อะไรจากเราเพื่อเริ่มต้น
5. รอคำสั่งจากเรา ห้ามสร้างไฟล์หรือเริ่ม implement ก่อน

เมื่อเราให้ design direction แล้ว ค่อยช่วยแตกเป็น HTML design stage แบบมี version,
review checkpoint และ acceptance gate ชัดเจน โดยให้เราตัดสินใจและ approve ทุกจุดสำคัญ
ก่อนเดินหน้าต่อ
