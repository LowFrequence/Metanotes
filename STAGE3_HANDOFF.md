# MetaNotes — Stage 3 Handoff

อัปเดต: 2026-12-05

## สถานะปัจจุบัน

MetaNotes ผ่านการออกแบบ HTML ใน Stage 2C–2H แล้ว และมี final lock ของ workflow หลักครบถ้วน งานถัดไปคือ Stage 3: Swift App Foundation

Stage 3 ยังไม่เริ่ม implementation จริงแบบเต็มรูปแบบ สถานะใน roadmap คือ `Queued` ส่วน SwiftUI shell scaffold ถูกสร้างไว้แล้วเพื่อเป็นจุดเริ่มต้นเท่านั้น

## Source of Truth

ใช้ไฟล์ต่อไปนี้เป็นหลักในการตัดสินใจ ห้ามสร้าง behavior ใหม่ที่ขัดกับไฟล์เหล่านี้

- `ROADMAP.md`
- `.codex/locks/metanotes-lock.md`
- `stage2c-option3-monitor-split-v0-13.html` — Add Files และ inline file review
- `stage2d-add-files-inline-validation-v1-9.html` — Review Files final anchor
- `stage2e-columns-mapping-v1-5.html` — Columns & Mapping
- `stage2f-q-autofill-v0-4.html` — Q & Auto-fill Alternate A
- `stage2g-generate-verify-v0-11.html` — Generate & Verify
- `stage2h-save-export-v0-3.html` — Save & Export normal path

ไฟล์ Swift ที่มีอยู่แล้ว:

- `MetaNotesApp/Package.swift`
- `MetaNotesApp/Sources/MetaNotesApp/MetaNotesApp.swift`
- `MetaNotesApp/Sources/MetaNotesApp/ContentView.swift`

หมายเหตุ: shell scaffold เคย build ผ่านแล้ว แต่ยังไม่มี file importer, drag-and-drop, data model หรือ export integration ที่ถือว่าเสร็จสมบูรณ์

## สิ่งที่ถูก discard

Fixed Analog exploration และ button study ทุกเวอร์ชันถูก discard แล้ว ไม่ใช่ source of truth และห้ามนำมาเป็น visual reference ต่อ ได้แก่ไฟล์ที่ขึ้นต้นด้วย:

- `stage2-fixed-analog-`
- `stage2-fixed-analog-button-study-`

ไฟล์เหล่านี้เก็บไว้เพื่อประวัติและ rollback เท่านั้น

## กติกาที่ห้ามเปลี่ยน

- MetaNotes ต้องใช้ authoritative Shot Log template ที่มี `VFX`
- title row ต้องคงตาม reference: `Shot Notes X Shot Log v4`
- การ sort ต้องรองรับ camera A–Z และ sort roll number / clip number ตามกติกาที่ล็อกไว้
- `Camera Name` และ `Camera Angle` auto-fill จากตัวอักษรแรกของ clip name เป็น uppercase
- Q กรอกครั้งเดียวและเติมลง output rows ตามกติกาเดิม; Q เว้นว่างได้
- source-derived values ต้อง copy จาก source แบบ raw 100% ห้าม edit, fill, normalize, convert หรือคำนวณใหม่
- source blank ต้องคงเป็น blank
- source column ที่ไม่มีในบางไฟล์ให้ output เป็น blank โดยไม่แทนค่าจากที่อื่น
- duplicate clip ข้ามไฟล์เป็น blocking error ทันทีถ้า compared value แตกต่างแม้แต่หนึ่งค่า
- duplicate ที่ exact match 100% ให้ผ่านและใช้เพียง row เดียว
- mapping ครั้งแรกใช้ exact header match เท่านั้น; ถ้าไม่พบให้ user เลือกเอง
- column management ใช้ template เดิมเป็นฐาน, Add New Column เพิ่มท้ายสุด, rename ได้, reorder ได้ และลบได้ตามกติกาที่ล็อก
- workflow หลักมี 6 ส่วน: Add Files, Review Files, Columns & Mapping, Q & Auto-fill, Generate & Verify, Save / Export
- ไม่ต้องแสดง step navigation ให้ user เห็น
- HTML ที่ล็อกแล้วต้องเป็นต้นแบบของ Swift ไม่ใช่ให้ Swift สร้าง visual direction ใหม่เอง

## Scope ของ Stage 3

เป้าหมายคือสร้าง native macOS shell และโครง state ให้ตรงกับ HTML ที่ล็อกแล้ว โดยยังไม่ลงลึก data engine และ Numbers automation จนกว่าจะถึง stage ที่เหมาะสม

ลำดับงานที่ควรทำ:

1. ตรวจ shell ที่มีอยู่และยืนยันว่าเปิดได้บนเครื่อง
2. วาง app shell, window structure และ state routing ให้รองรับ 6 ส่วนของ workflow
3. วาง state model สำหรับ import session และ workflow gating
4. เตรียม file importer และ drag-and-drop boundary
5. เตรียม model สำหรับ source files, source sheets, target columns, mappings และ issues
6. เชื่อม UI กับ state โดยรักษา behavior ที่ล็อกไว้
7. ทำ review checkpoint ก่อนเริ่มเชื่อม Numbers automation หรือ output generation จริง

## งานที่ยังเปิดอยู่

- Numbers v13.0 runtime test ยังไม่ผ่าน release gate
- failure-state QA ของ Numbers และ automation permission ยังเปิดอยู่
- Stage 2H warning / failure states สำหรับ folder access, save error และ partial save ยังต้องออกแบบเพิ่มเติม
- Generate & Verify blocking error / warning states ยังเป็น open design item

งานที่เปิดอยู่เหล่านี้ห้ามถูกแก้ด้วยการเดา behavior เอง หากกระทบ UI หรือ flow ให้หยุดและขอ design decision ก่อน

## Acceptance Gate ของ Stage 3

- app shell เปิดได้บน macOS
- window และ visual hierarchy สอดคล้องกับ HTML final locks
- state routing ของ workflow หลักไม่ข้ามขั้นโดยผิดกติกา
- file importer และ drag-and-drop มี boundary ชัดเจน แม้ data engine ยังไม่เสร็จ
- ไม่มีการแก้ source metadata หรือเปลี่ยน raw-value fidelity
- ไม่มีการนำ Fixed Analog exploration กลับมาใช้

## วิธีทำงานต่อ

เริ่มจากอ่าน handoff นี้, `ROADMAP.md`, และ `.codex/locks/metanotes-lock.md` ก่อนทุกครั้ง จากนั้นตรวจ `MetaNotesApp/` ที่มีอยู่ แล้วสรุปแผน Stage 3 checkpoint แรกเป็นภาษาไทยให้ผู้ใช้ approve ก่อนลงมือแก้โค้ด
