# MetaNotes — Stage 3 First Chat

คุยต่อโปรเจกต์ MetaNotes โดยเริ่มที่ Stage 3: Swift App Foundation

ก่อนทำอะไร ให้อ่านไฟล์ต่อไปนี้ให้ครบ:

- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/STAGE3_HANDOFF.md`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/ROADMAP.md`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/.codex/locks/metanotes-lock.md`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/MetaNotesApp/Package.swift`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/MetaNotesApp/Sources/MetaNotesApp/MetaNotesApp.swift`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/MetaNotesApp/Sources/MetaNotesApp/ContentView.swift`

และตรวจ final HTML anchors เหล่านี้เพื่อเข้าใจ behavior และ visual hierarchy:

- `stage2c-option3-monitor-split-v0-13.html`
- `stage2d-add-files-inline-validation-v1-9.html`
- `stage2e-columns-mapping-v1-5.html`
- `stage2f-q-autofill-v0-4.html`
- `stage2g-generate-verify-v0-11.html`
- `stage2h-save-export-v0-3.html`

สิ่งที่ต้องเข้าใจให้ชัด:

- Stage 2C–2H final lock แล้ว และต้องใช้เป็น source of truth ของ Swift
- Stage 3 คือการแปลง design และ workflow ที่ล็อกแล้วให้เป็น native macOS shell
- Swift ห้ามสร้าง visual direction ใหม่หรือเปลี่ยน behavior ที่ล็อกไว้เอง
- Fixed Analog exploration และ button study ทุกเวอร์ชันถูก discard แล้ว ห้ามนำกลับมาใช้เป็น reference
- MetaNotes ต้องรักษา source metadata แบบ raw 100%: ไม่ edit, fill, normalize, convert หรือคำนวณค่าจาก source
- Q เป็น optional field และ camera auto-fill ต้องทำตาม lock เดิม
- mapping ใหม่ใช้ exact header match ก่อนเท่านั้น
- duplicate clip ที่ค่า compared ต่างกันแม้แต่หนึ่งค่าเป็น blocking error; exact match 100% ให้ใช้ row เดียว
- workflow หลักมี 6 ส่วน และไม่ต้องแสดง step navigation ให้ user เห็น
- งานที่ยังเปิดอยู่ เช่น Numbers v13.0 test และ failure-state design ห้ามเดา behavior เอง

หลังอ่านเสร็จ ให้ตอบกลับแค่สิ่งต่อไปนี้ก่อน:

1. สรุปความเข้าใจของ Stage 3 และเป้าหมายของมัน
2. ยืนยันว่า final lock ของ Stage 2C–2H จะถูกใช้เป็น source of truth
3. สรุปสิ่งที่มีอยู่แล้วใน `MetaNotesApp/`
4. เสนอ Stage 3 first checkpoint แบบสั้น ๆ
5. ระบุว่ายังไม่มีการแก้ไฟล์หรือเริ่ม implement

ห้ามสร้างไฟล์ แก้โค้ด หรือเริ่ม build feature ก่อนที่เราจะ approve first checkpoint

ให้สื่อสารภาษาไทยเท่านั้น และใช้ศัพท์เท่าที่จำเป็น เราเป็น Head of Design และจะเป็นคน approve จุดสำคัญทุกจุด
