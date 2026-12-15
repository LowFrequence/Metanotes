# MetaNotes Roadmap

Destination: สร้าง macOS app ที่นำ metadata CSV จาก production ไปเติมตาม Shot Log CSV template ได้อย่างถูกต้อง 100% ตรวจสอบ duplicate และ sorting ได้ชัดเจน และ export เป็น CSV ที่ใช้งานกับ Shot Notes X ได้จริง

## Current State

- อ่านและวิเคราะห์ brief, metadata CSV, Shot Log template และ reference output แล้ว
- ยืนยันว่า template version ที่มี `VFX` เป็น authoritative template
- ยืนยัน sorting key: camera letter → roll number ก่อน `C` → clip number หลัง `C`
- ยืนยัน duplicate clip ข้ามไฟล์: ถ้า row ต่างกันแม้เพียงหนึ่ง column ที่ใช้ตรวจ ต้องหยุดและรายงาน issue ทันที; ถ้า exact match 100% ให้ผ่านและใช้เพียง row เดียว
- ยืนยันว่า CSV ต้องมี title row `Shot Notes X Shot Log v4`
- ยืนยัน compatibility scope ของ release นี้: Numbers 14.5 latest runtime และ v13-origin reference บน 14.5; actual Numbers v13.0 runtime test ถูก defer และไม่ถูกอ้างว่า tested
- ยืนยันว่า UI design จะทำเป็น HTML ให้จบก่อน แล้วจึง integrate เป็น Swift code
- ยืนยัน source of truth: MetaNotes ทำหน้าที่รวมและ copy ค่า metadata จาก source sheets ไปยัง output แบบ raw 100% โดยไม่แก้ เติม แปลง หรือ normalize source-derived values
- อัปเดต 2026-12-12: `Brief/Shot Log Template/Shot Log Template.csv` เป็น authoritative runtime template; current release ใช้ CSV-native workflow และไม่เรียก Numbers หรือ `osascript`

## Working Priorities

1. Data fidelity และ template compatibility
2. Duplicate detection, validation และ export safety
3. Workflow clarity และ mapping preview
4. UI polish

## Stage 0: Product and Data Contract — Locked

Goal: เปลี่ยน brief และ reference ให้เป็นกติกาที่ implementation ใช้ร่วมกันได้

- [x] ยืนยัน source-to-target mapping หลัก
- [x] ยืนยัน camera A–Z และ sorting rule
- [x] ยืนยัน duplicate clip comparison: ต่างกันแม้หนึ่ง column เป็น blocking issue; exact match 100% ผ่านและ dedupe เหลือ row เดียว
- [x] ยืนยัน VFX template และ CSV title row
- [x] บันทึกข้อกำหนดใน `.codex/locks/metanotes-lock.md`

Acceptance check: ไม่มี rule สำคัญของ import, sorting, template หรือ export ที่ขัดกัน

Priority: Must

## Stage 1: Numbers Compatibility and Export Spike

Goal: พิสูจน์ความเสี่ยงสูงสุดก่อนทำ production app โดยใช้ Numbers จริง

- [x] เปิด template ที่มี VFX ผ่าน Numbers automation
- [x] เติมข้อมูลตัวอย่าง 221 rows ลง table เดิมโดยไม่สร้าง schema ใหม่
- [x] ตรวจว่า column order, header, style และ VFX ยังอยู่ครบ
- [x] export เป็น `.numbers` และ `.csv`
- [x] ตรวจว่า CSV มี title row ตาม reference
- [x] ทำ round-trip comparison ระหว่าง expected data กับ exported CSV
- [x] ทดสอบ Numbers latest ที่ติดตั้งอยู่บนเครื่องนี้ (14.5)
- [x] เปิดและเติมไฟล์ reference ที่มีต้นทางจาก Numbers 13.0 บน Numbers 14.5 ได้สำเร็จ
- [x] ตัด actual Numbers v13.0 runtime test ออกจาก current release scope ตาม approved decision
- [ ] ตรวจ behavior เมื่อ Numbers ไม่ได้ติดตั้งหรือ automation permission ไม่พร้อม

Acceptance check: ผ่าน structural check และ data comparison 100% บน authoritative template และ v13-origin reference บน Numbers 14.5; actual Numbers v13.0 runtime test ถูก defer ออกจาก current release scope และไม่ถูกอ้างว่า tested

Risk / watchpoint: พบจริงว่า Numbers 14.5 auto-convert ค่า fraction เช่น `2 4/10` เป็น `2 2/5`; mitigation คือบังคับ data range เป็น text ก่อนเขียน แล้วทำ round-trip comparison ทุกครั้ง

Priority: Must

## Stage 2: UI Design in HTML — Full Design Stage

Status: In progress — Final locked Stage 2C–2H restored; Fixed Analog exploration discarded

Goal: ออกแบบ workflow และ visual system ของ MetaNotes ใน HTML ให้เสร็จก่อนเริ่ม Swift UI integration

Design owner: ผู้ใช้เป็น Head of Design

Stage 2B focus: กำหนด screen architecture, component ownership, workflow gates,
settings boundary และ review checkpoints ก่อนเริ่มสร้าง HTML

Current visible workflow: 6 steps — Add Files, Review Files, Columns & Mapping,
Q & Auto-fill, Generate & Verify, and Save / Export

Stage 2B recap: Architecture Review v0.1 approved. Stage 2C begins with the
App shell, Add Files, and Review Files HTML structure.

- [x] สรุป screen map ของ primary workflow และ universal settings
- [x] จับคู่ component กับแต่ละ step และกำหนดหน้าที่ของแต่ละส่วน
- [x] กำหนด state ที่แต่ละ screen ต้องรองรับ
- [x] กำหนด review checkpoint และ acceptance gate ของ HTML stage

Stage 2C focus: ปิด visual anchor ของ Add Files ด้วย Option 3 Monitor Split v0.13
และรักษา shell, material language, split layout และ interaction cue ที่ผู้ใช้ approve
ไว้เป็นฐานของ screen ถัดไป

- [x] สร้าง focused App shell + Add Files HTML v0.3 จาก Option 2 base
- [x] สร้าง Add Files state comparison HTML v0.4 สำหรับ Empty และ Files added state
- [x] ปรับ state comparison เป็น v0.5 ด้วย functional dividers และหลาย base color tone ตาม design ref
- [x] ปรับ Files added state v0.6 ให้รายชื่อไฟล์แสดงอยู่ภายใน drop box และลด side zone เหลือ summary
- [x] กลับมาใช้ v0.5 เป็น active base และเพิ่มสัดส่วน action bar / Review files ให้เห็นชัดขึ้น
- [x] เพิ่ม negative space ใน action bar ของ v0.5 และตรึงข้อความ drop box ให้เหมือนกันทั้งสอง state
- [x] ใช้ blank drop-zone design เดียวกันทั้งสอง state และเพิ่มสัดส่วน action bar ของ v0.5 ให้มีพื้นที่ว่างชัดเจนขึ้น
- [x] ปรับ action bar ของ v0.5 ลงเหลือครึ่งหนึ่งตามการ review ล่าสุด โดยคงขนาดปุ่มเดิม
- [x] สร้าง comparison HTML สำหรับ Review files button 2 แบบ: knob / coral และ toggle / yellow
- [x] เลือกโครงสร้าง knob ของ Option 1 และเปลี่ยน accent ของ Review files เป็นสีเหลืองใน v0.5
- [x] ลบ drop shadow ของปุ่ม Review files ใน v0.5 ตามการ review ล่าสุด
- [x] เก็บ v0.5 ปุ่ม knob สีเหลืองแบบ flat เป็น Alternate A
- [x] ปรับ Alternate B เป็นปุ่ม Review files เดี่ยวแบบ recessed hardware control จากภาษาของ CD Walkman / radio
- [x] สร้าง Alternate B button color comparison v0.2: graphite และ yellow recessed rounded rectangle
- [x] ปรับ typography ของ Alternate B ให้ blend กับ recessed texture ด้วย sans ที่โค้งมนขึ้นและ engraved contrast
- [x] ปรับ Alternate B ให้เป็น square hardware tile พร้อมวงกลม recessed ที่เห็น gradient และ inner shadow ชัดขึ้น
- [x] ปรับ Alternate B ให้ใช้ label `Review files` นอกปุ่ม ลดโทนปุ่มเป็น graphite เข้ม และเพิ่ม depth ของ recessed center
- [x] สร้าง Alternate B recessed button options v0.3 เฉพาะ Files added state: Integrated Sand และ Soft Graphite
- [x] สร้าง Alternate B Option 1 recessed v0.4 แยกไฟล์ใหม่: same-tone surface และ deeper recessed center
- [x] สร้าง Alternate B Option 1 recessed v0.5 แยกไฟล์ใหม่: เอาจุดเหลืองออกและใช้ลูกศรสีส้มเป็น action cue
- [x] สร้าง Alternate B Option 1 recessed v0.6 แยกไฟล์ใหม่: orange recessed center, grouped Review files label และ speaker grille drop zone
- [x] สร้าง Alternate B Option 1 recessed v0.7 แยกไฟล์ใหม่: คืน drop zone แบบ v0.5 และเอา label Review files ออก
- [x] สร้าง Alternate B Option 1 recessed v0.8 แยกไฟล์ใหม่: ลดความกว้างของ preview และ UI ลงประมาณ 50% ให้ compact ขึ้น
- [x] สร้าง Alternate B Option 1 recessed v0.9 แยกไฟล์ใหม่: ลดเฉพาะความกว้าง 50% โดยคงความสูงเดิม
- [x] สร้าง Alternate B Option 1 recessed v1.0 แยกไฟล์ใหม่: ลดเฉพาะความกว้าง 30% โดยคงความสูงเดิม
- [x] สร้าง Alternate B Option 1 recessed v1.1 แยกไฟล์ใหม่: lock ขนาด app ตาม v1.0 และปรับเฉพาะขนาด typography/icon ใน Drop zone
- [x] สร้าง Alternate B Option 1 recessed v1.2 แยกไฟล์ใหม่: ปรับเฉพาะ color และ material language จาก warm cream เป็น cool silver hardware
- [x] สร้าง Alternate B Option 1 recessed v1.3 แยกไฟล์ใหม่: ลด gradient และรวม light gray surfaces ให้เป็น material tone เดียวกัน
- [x] สร้าง Alternate B Option 1 recessed v1.4 แยกไฟล์ใหม่: ปรับ divider เป็น recessed seams และเปลี่ยนกรอบ Drop zone เป็น patterned hardware frame จาก ref ใหม่
- [x] สร้าง Alternate B Option 1 recessed v1.5A แยกไฟล์ใหม่: เปลี่ยนกรอบ Drop zone เป็น rounded inset panel ตาม ref 3.28.40
- [x] สร้าง Alternate B Option 1 recessed v1.5B แยกไฟล์ใหม่: เพิ่ม asymmetric notch และโค้งล่างแบบหน้าจอสีดำตาม ref 3.27.44
- [x] สร้าง Alternate B Option 1 recessed v1.6 แยกไฟล์ใหม่: ทำ concave center ในครึ่งล่าง ย้าย label เข้าโซนเว้า เหลือ icon ในจอดำ และลดน้ำหนักขอบ/เงา
- [x] สร้าง Alternate B Option 1 recessed v1.8 แยกไฟล์ใหม่: ย้าย label กลับขึ้นด้านบน ใช้ speaker-line pattern ใน concave recess และเอา bottom divider ออก
- [x] สร้าง Alternate B Option 1 recessed v1.9 แยกไฟล์ใหม่: เปลี่ยน concave recess จาก speaker-line เป็น dot matrix pattern ตาม ref
- [x] สร้าง Alternate B Option 1 recessed v1.10 แยกไฟล์ใหม่จากฐาน v1.5A: ลด outline และ inner shadow ของ Drop zone ให้เป็น flat inset panel ตาม ref
- [ ] ออกแบบ app shell และ navigation model จาก design direction ของผู้ใช้
- [ ] ออกแบบ import screen สำหรับลาก CSV หลายไฟล์หรือเลือกทีละไฟล์
- [ ] ออกแบบ source/target mapping summary และการเปลี่ยน target column
- [ ] ออกแบบ duplicate issue state ที่หยุด export เมื่อ duplicate rows มีค่าต่างกัน
- [ ] ออกแบบ sorting, generate และ verification summary โดยไม่แสดง full output table เป็น step แยก
- [ ] ออกแบบ Q input และ auto-fill state
- [ ] ออกแบบ export screen สำหรับ Numbers / CSV
- [ ] ออกแบบ empty, loading, success, warning และ blocking error states
- [ ] ตรวจ visual hierarchy, table readability และ workflow clarity ใน HTML
- [x] ล็อก HTML version และ preview เป็น design anchor: Option 3 Monitor Split v0.13 (แทน v1.10 Flat Inset)
- [x] สร้าง Option 3 Monitor Split v0.1 แยก branch จาก v1.10: เปลี่ยนเป็น 2-panel split, silver Drop zone ซ้าย, black file monitor ขวา และ Next control ใน concave lower center
- [x] สร้าง Option 3 Monitor Split v0.2 แยกไฟล์ใหม่: ลดความสูง monitor เหลือประมาณครึ่งหนึ่ง เพิ่ม liquid-glass treatment และเปลี่ยน Next เป็น circular knob ที่แสดงเต็มวง
- [x] สร้าง Option 3 Monitor Split v0.3 แยกไฟล์ใหม่: เปลี่ยน monitor เป็นสี่เหลี่ยมเต็ม ตัด concave และย้าย Next ไปอยู่ใน control panel ด้านล่าง
- [x] สร้าง Option 3 Monitor Split v0.4 แยกไฟล์ใหม่: ตัด liquid glass ออก ลด shadow และจัด top ของ monitor ให้ align กับ Drop zone
- [x] สร้าง Option 3 Monitor Split v0.5 แยกไฟล์ใหม่: เพิ่ม speaker dot pattern แบบ subtle ในพื้นที่ว่างของ control panel โดยไม่รบกวน Next knob
- [x] สร้าง Option 3 Monitor Split v0.6 แยกไฟล์ใหม่: ขยาย speaker grille ให้เต็มพื้นที่ขึ้น เพิ่มความคม ความเข้ม และความสม่ำเสมอของ dot matrix
- [x] สร้าง Option 3 Monitor Split v0.7 แยกไฟล์ใหม่: เปลี่ยน Next knob เป็นปุ่มสี่เหลี่ยมสีส้ม และเพิ่ม label `NEXT` น้ำหนักเบาด้านบน
- [x] สร้าง Option 3 Monitor Split v0.8 แยกไฟล์ใหม่: ลดขนาดและ visual weight ของปุ่ม Next ให้ minimal ตาม ref
- [x] สร้าง Option 3 Monitor Split v0.9 แยกไฟล์ใหม่: เปลี่ยนปุ่ม Next เป็น square สีส้ม และเอา label `NEXT` ออก
- [x] สร้าง Option 3 Monitor Split v0.10 แยกไฟล์ใหม่: ลดการนูนสองชั้นของปุ่ม Next ให้เป็น solid orange button แบบ flat hardware ตาม ref
- [x] สร้าง Option 3 Monitor Split v0.11 แยกไฟล์ใหม่: เปลี่ยน Next เป็น silver gray, icon เป็นดำ และเพิ่ม indicator lights 2 จุดสำหรับ files-added state
- [x] สร้าง Option 3 Monitor Split v0.12 แยกไฟล์ใหม่: จัดตัวปุ่ม Next ให้อยู่กึ่งกลางแนวตั้งเดียวกับ speaker grille โดยแยก indicator lights ออกจากการคำนวณตำแหน่ง
- [x] สร้าง Option 3 Monitor Split v0.13 แยกไฟล์ใหม่: ลดขนาด indicator lights ให้เท่ากับ dot pattern ใน speaker grille

Stage 2D focus: เปลี่ยน Review Files จากหน้าที่แยกออกมาเป็น inline validation
component ภายใน Add Files โดยใช้ shell ของ v0.13 เป็นฐาน และทำให้ผู้ใช้เห็น
ผลตรวจของแต่ละไฟล์ทันทีโดยไม่ทำให้หน้ากลายเป็นตารางข้อมูลที่แน่นเกินไป

- [x] ยืนยัน architecture ของ Review Files: inline file list, duplicate check, replace/remove และ Continue gate ภายใน Add Files
- [x] กำหนด state หลัก: files ready, duplicate blocking และ file validation issue
- [x] กำหนดวิธีแสดง duplicate ให้ mark ทุกไฟล์ที่เกี่ยวข้องเมื่อ row ต่างกัน และให้ไฟล์ที่ไม่เกี่ยวข้องคงสถานะผ่าน
- [x] สร้าง Review Files HTML prototype v0.1 จาก Option 3 Monitor Split v0.13 สำหรับ ready state (exploratory; ไม่ใช่ normal workflow แยกหน้า)
- [x] สร้าง Add Files inline validation HTML prototype v0.1 สำหรับ duplicate blocking state: สองไฟล์ที่เกี่ยวข้องขึ้น error, ไฟล์ที่ไม่เกี่ยวข้องยังผ่าน และ Next disabled
- [x] สร้าง inline validation v0.2 สำหรับปรับตำแหน่ง status icon, สี pass/error, disabled Next สีส้ม และ all-pass indicator สีเขียว
- [x] สร้าง inline validation v0.3 แยกไฟล์ใหม่: คืนปุ่ม Next เป็น silver gray เดิม และใช้สีของ indicator lights แยกตาม state — orange เมื่อมี error, green เมื่อ all-pass
- [x] สร้าง inline validation v0.4 แยกไฟล์ใหม่: ทำทั้ง error row ให้กดได้, เพิ่ม hover/selected state, hint `Select a file to review` และเปิด duplicate detail ใน monitor เดิม
- [x] สร้าง inline validation v0.5 แยกไฟล์ใหม่: เปลี่ยน selected accent จากเส้นด้านข้างเป็นจุดวงกลมเล็กสีส้ม เพื่อให้สอดคล้องกับภาษาของ indicator และ dot pattern
- [x] สร้าง inline validation v0.6 แยกไฟล์ใหม่: ย้าย selected indicator ไปไว้หน้าชื่อไฟล์ด้านบนซ้ายและเพิ่มขนาดเล็กน้อยให้มองเห็นชัดขึ้น
- [x] สร้าง inline validation v0.7 แยกไฟล์ใหม่: ให้จุดวงกลมขนาดประมาณ 3px แสดงทั้งตอน hover และ selected โดยวางแบบ absolute หน้าตัวอักษรแรกเพื่อไม่ให้ชื่อไฟล์ขยับ
- [x] สร้าง inline validation v0.8 แยกไฟล์ใหม่: เพิ่ม overflow state ที่เลื่อนเฉพาะ file list ภายใน monitor โดยตรึง header, file detail area และ Next panel ไว้ที่เดิม
- [x] สร้าง inline validation v0.9 แยกไฟล์ใหม่: แสดง issue overflow ของ duplicate clip 10 รายการใน file detail area
- [x] ปรับ inline validation v1.0 แยกไฟล์ใหม่: แยก issue list ให้มีพื้นที่ scroll ของตัวเอง
- [x] ปรับ inline validation v1.1 แยกไฟล์ใหม่: คงรายชื่อ source ทั้ง 3 ไฟล์ให้เห็นพร้อมกัน และให้ scroll เฉพาะ duplicate issue list
- [x] ปรับ inline validation v1.2 แยกไฟล์ใหม่: คืน selected/hover indicator จุดส้มขนาด 3px ให้อยู่ภายใน file list โดยไม่ทำให้ชื่อไฟล์ขยับ และยืนยัน issue scope ตามไฟล์/header sheet ที่เลือก
- [x] ปรับ inline validation v1.3 แยกไฟล์ใหม่: คืนตำแหน่งและ sizing จุดส้มตาม v0.7 และให้แสดงเฉพาะเมื่อ user click เลือกไฟล์แล้ว ไม่แสดงตอน hover
- [x] Final lock inline review แบบแยก scope: ใช้ v0.7 เป็น base design/selected indicator และใช้ v1.2 เฉพาะ error issue display กับ issue overflow
- [x] สร้าง inline validation v1.4 แยกไฟล์ใหม่: เพิ่ม checking indicator แบบ transient และ action area สำหรับ `Replace` / `Remove` ใน error detail
- [x] ปรับ inline validation v1.5 แยกไฟล์ใหม่: หลัง Remove อัปเดตจำนวนไฟล์, peer status และ indicator ให้สอดคล้องกับสถานะ checking
- [x] ปรับ inline validation v1.6 แยกไฟล์ใหม่: ตัด `Replace / Remove` actions ออก และใช้ icon `×` หลัง error icon เป็น remove action เดียว พร้อมคืน file row sizing ตาม v0.7
- [x] ปรับ inline validation v1.7 แยกไฟล์ใหม่: แก้ remove state ให้ซ่อน issue detail หลังลบไฟล์ และคง typography/row metrics เท่ากับ v0.7
- [x] ปรับ inline validation v1.8 แยกไฟล์ใหม่: ให้ทุก file row มี remove icon `×` เป็น default control ซ่อนไว้และแสดงเมื่อ hover โดยไม่เปลี่ยน locked sizing
- [x] ปรับ inline validation v1.9 แยกไฟล์ใหม่: ย้าย remove icon `×` ให้อยู่ถัดจากชื่อไฟล์ ก่อน status icon ในทุก file row
- [x] เติม checking state รวมถึงรายละเอียด issue และ Replace / Remove interaction ใน inline component ผ่าน prototype v1.5
- [x] Review checkpoint: ผู้ใช้ approve hierarchy, issue treatment และ Continue behavior ก่อนแตก state อื่น

Acceptance check: ผู้ใช้เป็นผู้ตั้งต้นและอนุมัติ HTML prototype ครบทุก primary flow และ edge state ก่อนเริ่ม integrate เป็น Swift; assistant-generated exploratory prototype ยังไม่ถือเป็นงานของ Stage 2

Risk / watchpoint: ห้ามให้ Swift implementation เริ่มสร้างหน้าตาแทน design stage นี้ และห้ามให้ข้อจำกัดของ framework เปลี่ยน design โดยไม่มีการตัดสินใจร่วมกัน

Priority: Must

## Stage 2E: Columns & Mapping Design

Status: Complete — design anchor approved; Swift source-header behavior recorded

Goal: ออกแบบหน้าจอเลือก, เพิ่ม, rename, reorder และลบ output columns โดยยึด template เดิมเป็นฐาน และทำให้ mapping กับ source metadata เข้าใจง่ายโดยไม่ทำให้ผู้ใช้ต้องจัดการรายละเอียดเบื้องหลัง

- [x] ทบทวน column behavior ที่ล็อกไว้: เพิ่ม column ใหม่ไว้ท้ายรายการ, rename ในแถวโดยตรง, drag handle แสดงตลอด, และลบทันทีตามข้อจำกัดของ template
- [x] กำหนด hierarchy ของ Columns & Mapping surface และจุดที่ผู้ใช้ต้องตัดสินใจ
- [x] กำหนด mapping behavior: exact-match auto-fill ก่อน และ blank state เมื่อไม่พบ match
- [x] ออกแบบ preset entry point ใน workflow และ Settings ให้สอดคล้องกัน
- [x] ล็อก design language และ visual direction ของ Stage 2E จาก Add Files surface และ Design REF ทั้งหมด
- [x] สร้าง HTML prototype v0.1 แบบ versioned: loaded-template state, inline rename, always-visible drag handles, source mapping select, `Add New Column`, Preset control และ Continue gate
- [x] สร้าง HTML prototype v0.2 แบบ versioned: เปลี่ยน silver gray เป็นพื้นหลัก และใช้ charcoal เป็น recessed workspace เฉพาะรายการ column
- [x] สร้าง HTML prototype v0.3 แบบ versioned: คง silver gray เป็นพื้นหลัก, ใช้ charcoal เฉพาะ Source metadata select และเพิ่ม modular panel ให้แต่ละ column row
- [x] สร้าง HTML prototype v0.4 แบบ versioned: ใช้ silver gray ทั้งหน้าหลัก, แสดง 7 rows แรกเต็ม, ตัด `Shot Log`, เปลี่ยน source/preset เป็น custom dropdown, เพิ่ม preset naming modal และแยก bottom action panel
- [x] สร้าง HTML prototype v0.5 แบบ versioned: ลด visible rows เหลือ 6 แถวให้เห็นเต็ม, ย้ายจำนวนคอลัมน์ไปไว้ใน header ของ bottom panel และเปลี่ยน `Save as Preset` เป็นปุ่มวงกลมพร้อม modal เดิม
- [x] สร้าง HTML prototype v0.6 แบบ versioned: เปลี่ยน `Save as Preset` เป็น compact knob control ตาม ref, คืน bottom action panel เป็นโครง v0.4 และย้าย `32` ไปต่อท้าย `Output column`
- [x] สร้าง HTML prototype v0.7 แบบ versioned: ตัด knob ซ้อนด้านในออก เหลือปุ่มวงกลมพื้นผิวเดียวขนาดเล็กและเรียบขึ้น โดยคง modal เดิม
- [x] สร้าง HTML prototype v0.8 แบบ versioned: ใช้ orange material แบบ active hardware control กับปุ่มวงกลม และเปลี่ยนข้อความทั้งหมดเป็น `Save Preset`
- [x] สร้าง HTML prototype v0.9 แบบ versioned: ลดปุ่มให้ใกล้ขนาด preset field, เปลี่ยนเป็น silver gray แบบ flat พร้อม save icon สีส้ม และเปลี่ยน bottom panel เป็น recessed full-width divider
- [x] สร้าง HTML prototype v1.0 แบบ versioned: ใช้ปุ่มวงกลม silver ขนาดเล็กที่มี recess ตรงกลาง และเปลี่ยน save icon เป็น play cue สีส้มตาม ref
- [x] สร้าง HTML prototype v1.1 แบบ versioned: ตัด recess ออก ใช้ปุ่มวงกลม silver แบบ joystick และใช้ play icon สีดำแบบเรียบให้เข้าภาษากับปุ่ม Continue
- [x] สร้าง HTML prototype v1.2 แบบ versioned: ทำปุ่มให้ flat ไม่มีเงา/gradientนูน และใช้ play icon สีส้มเป็น accent เพื่อแยกจากปุ่ม Continue
- [x] สร้าง HTML prototype v1.3 แบบ versioned: เพิ่ม visible rows เป็น 7 แถว และปรับ custom dropdown ให้ลอยเหนือ panel/list ด้วย floating layer ที่ไม่ถูกตัดโดย overflow
- [x] สร้าง HTML prototype v1.4 แบบ versioned: แก้ browser crash risk โดยถอด `MutationObserver` ออกจาก floating dropdown และใช้ event-driven positioning แทน พร้อมคง dropdown layer ที่ลอยเหนือ panel
- [x] สร้าง HTML prototype v1.5 แบบ versioned: ล็อกความกว้าง floating dropdown ให้เท่ากับ field โดย override ค่า `min-width: 100%` ที่ทำให้เมนูล้นไปทางขวา
- [x] ทำ review checkpoint และ acceptance gate ก่อนเริ่ม Stage 2F

Acceptance check: ผู้ใช้สามารถเข้าใจและจัดการ output columns ได้โดยไม่ต้องรู้กลไกภายใน; ทุก mapping ที่ไม่ exact-match แสดงเป็น blank state ให้ตัดสินใจอย่างชัดเจน; template source และ raw-value fidelity ไม่ถูกเปลี่ยน

Priority: Must

## Stage 2F: Q & Auto-fill Design

Status: Locked — Alternate A / HTML v0.4 final

Goal: ออกแบบหน้าสำหรับระบุค่า Q และแสดงการ auto-fill ไปยัง output rows โดยรักษา source metadata แบบ raw 100%

Design direction: สืบต่อ design language ที่ล็อกไว้ใน Stage 2E และ Add Files โดยไม่สร้าง visual system ใหม่

- [x] กำหนด interaction ของ Q input และจุดที่ผู้ใช้ต้องกรอกค่า
- [x] กำหนด state ของ Q: empty, entered, applied และ validation/error
- [x] กำหนดการแสดงผลว่า Camera Name และ Camera Angle ถูก auto-fill อย่างไรโดยไม่สร้าง status ที่ซับซ้อน
- [x] กำหนดความสัมพันธ์กับ Columns & Mapping และ Generate & Verify
- [x] สร้าง HTML prototype v0.1 แบบ versioned: single-session Q input, read-only Camera Name / Camera Angle auto-fill preview, Back / Continue actions และ validation state (`stage2f-q-autofill-v0-1.html`)
- [x] สร้าง HTML prototype v0.2 แบบ versioned: Q เริ่มต้นเป็น blank และ optional, ปรับ input affordance ให้ชัดขึ้น, ตัด explanatory copy และใช้ orange เป็น feedback color เดียว (`stage2f-q-autofill-v0-2.html`)
- [x] สร้าง HTML prototype v0.3 แบบ versioned: คืนสีเขียวให้ auto-fill text, ย้ายจุด indicator ไปหน้าชื่อ Camera Name / Camera Angle, ย่อ Q field ให้พอดีกับเลข 3 หลัก และใช้พื้น field สีดำ (`stage2f-q-autofill-v0-3.html`)
- [x] สร้าง HTML prototype v0.4 แบบ versioned: ขยาย Q field กลับเท่า v0.2, ตั้งค่าเริ่มต้นเป็น `00` และเพิ่ม quiet grille pattern ในพื้นที่ว่างของ Q panel (`stage2f-q-autofill-v0-4.html`)
- [x] เก็บ `stage2f-q-autofill-v0-4.html` เป็น Alternate A และสร้าง Alternate B v0.1 โดยขยาย black monitor ให้เป็นพื้นที่รีวิว Q / Camera Name / Camera Angle และย้าย Q input ไปฝั่งขวา (`stage2f-q-autofill-alternate-b-v0-1.html`)
- [x] สร้าง Alternate B v0.2 แยกไฟล์ใหม่: ลด scanline และ pixel-like treatment ให้ monitor คมขึ้นด้วยพื้นดำแบบ material gradient และเปลี่ยน Q field เป็น silver gray (`stage2f-q-autofill-alternate-b-v0-2.html`)
- [x] Final lock Stage 2F ที่ Alternate A (`stage2f-q-autofill-v0-4.html`); Alternate B ไม่ถูกเลือกเป็น final direction
- [x] ทำ review checkpoint และ acceptance gate ก่อนเริ่ม Stage 2G

Acceptance check: ผู้ใช้กรอก Q ได้ครั้งเดียว เข้าใจว่าค่าจะถูกใช้กับทุก output row และระบบไม่แก้หรือเติม source-derived metadata โดยเงียบ ๆ

Priority: Must

## Stage 2G: Generate & Verify Design

Status: Locked — HTML v0.11 final visual anchor

Goal: ออกแบบหน้าที่ให้ผู้ใช้สั่ง generate output แล้วเห็นการตรวจสอบกับ source metadata ก่อนจึงไปต่อ Save / Export โดยไม่แสดงข้อมูลเต็มทั้ง output table

Design direction: สืบต่อ Final Lock ของ Stage 2F Alternate A และ design language เดิมของ MetaNotes — compact floating app, silver-gray material, charcoal focus area, restrained status color และข้อมูลที่อ่านได้เร็ว

- [x] กำหนดหน้าที่ของ Generate & Verify ให้เป็นจุดตรวจหลัง Q & Auto-fill และก่อน Save / Export
- [x] กำหนดข้อมูลสรุปที่ต้องเห็น: output file, format, row count, column count และ source count
- [x] กำหนด verification report แบบย่อ: source values, row count, duplicate check และ sort order
- [x] สร้าง HTML prototype v0.1 แบบ versioned: ready state และ verified state ในไฟล์เดียว พร้อม Generate & Verify action (`stage2g-generate-verify-v0-1.html`)
- [x] สร้าง HTML prototype v0.2 แบบ versioned: ตัด header ซ้ำซ้อน, `Numbers + CSV`, `Source Sheets` และจำนวน source ออก เหลือ output summary กับ verification report ที่จำเป็น (`stage2g-generate-verify-v0-2.html`)
- [x] สร้าง HTML prototype v0.3 แบบ versioned: เพิ่ม orange เป็น action accent ที่ `Generate & Verify` และคง green ไว้เฉพาะ verified state (`stage2g-generate-verify-v0-3.html`)
- [x] สร้าง HTML prototype v0.4 แบบ versioned: รวม output summary กับปุ่ม Generate & Verify เป็น charcoal modular panel และเอา orange accent ออกจากหน้า (`stage2g-generate-verify-v0-4.html`)
- [x] สร้าง HTML prototype v0.5 แบบ versioned จากฐาน v0.2: แยก Rows และ Columns เป็น read-only mini panels โดยให้ label อยู่นอก panel และคืนปุ่มไว้ใน action bar (`stage2g-generate-verify-v0-5.html`)
- [x] สร้าง HTML prototype v0.6 แบบ versioned: ย่อ mini panels, จัด label/ตัวเลขให้อยู่กึ่งกลาง และเพิ่มน้ำหนักตัวอักษรของตัวเลขกับชื่อ output file (`stage2g-generate-verify-v0-6.html`)
- [x] สร้าง HTML prototype v0.7 แบบ versioned: แก้ cascade ของ style ให้ชื่อ output และตัวเลขเป็น bold จริง พร้อมคง mini panel ขนาดเล็กและ label ที่จัดกึ่งกลาง (`stage2g-generate-verify-v0-7.html`)
- [x] สร้าง HTML prototype v0.8 แบบ versioned: เปลี่ยน mini panel Rows / Columns เป็นสี muted steel gray ที่ไม่ใช่ดำ และยังอยู่ใน material language เดิม (`stage2g-generate-verify-v0-8.html`)
- [x] สร้าง HTML prototype v0.9 แบบ versioned: ทดลอง mini panel โทน burnt orange / warm yellow, ทำชื่อ output เป็น solid badge ตัวอักษรขาว และขยาย divider ให้เชื่อมกับ inner edge ของ modal (`stage2g-generate-verify-v0-9.html`)
- [x] สร้าง HTML prototype v0.10 แบบ versioned: เพิ่มความโค้งของ charcoal badge, คืน mini panel เป็น silver gray และใช้ orange เฉพาะตัวเลข (`stage2g-generate-verify-v0-10.html`)
- [x] สร้าง HTML prototype v0.11 แบบ versioned: คืนพื้น mini panel เป็น silver gray แบบเดิม โดยคงตัวเลขสีส้มและ badge จาก v0.10 (`stage2g-generate-verify-v0-11.html`)
- [x] ทบทวน visual hierarchy และถ้อยคำของ report กับผู้ใช้
- [ ] ออกแบบ blocking error / warning state ของ verification
- [x] Final lock Stage 2G ที่ `stage2g-generate-verify-v0-11.html`
- [x] ทำ review checkpoint และ acceptance gate ก่อนเริ่ม Stage 2H / Save & Export

Acceptance check: ผู้ใช้เข้าใจว่า output ถูกสร้างและตรวจเทียบแล้ว เห็นผลตรวจสำคัญโดยไม่ต้องอ่าน full output table และยังไม่สามารถไป Save / Export ก่อน verification ผ่าน

Priority: Must

## Stage 2H: Save & Export Design

Status: Locked — HTML v0.3 final visual anchor

Goal: ออกแบบหน้าที่ให้ผู้ใช้เลือก output format และบันทึก Numbers / CSV ได้อย่างชัดเจน โดยรองรับการเลือกทั้งสอง format พร้อมกัน และไม่ทำให้ผู้ใช้สับสนกับไฟล์ต้นฉบับ

Design direction: สืบต่อ Final Lock ของ Stage 2G และ design language เดิมของ MetaNotes — compact floating app, silver-gray material, modular panels, restrained status color และ action ที่เห็นชัด

- [x] กำหนด hierarchy ของ output formats และ default selection ใน prototype แรก โดยเลือก Numbers + CSV ไว้พร้อมกัน
- [x] ออกแบบ selection state สำหรับ Numbers, CSV และเลือกพร้อมกัน
- [x] ออกแบบ output filename / destination summary โดยไม่รบกวน source file
- [x] สร้าง HTML prototype v0.1 แบบ versioned (`stage2h-save-export-v0-1.html`)
- [x] สร้าง HTML prototype v0.2 แบบ versioned: เพิ่มปุ่ม `Choose folder` และแสดง selected-folder state โดยคง v0.1 ไว้สำหรับย้อนกลับ (`stage2h-save-export-v0-2.html`)
- [x] สร้าง HTML prototype v0.3 แบบ versioned: เปลี่ยนปุ่มเป็น `Destination`, ซ่อนข้อความ destination เดิม และตั้งค่าเริ่มต้นเบื้องหลังเป็น same folder as source (`stage2h-save-export-v0-3.html`)
- [x] ออกแบบ saving และ saved state สำหรับเลือกหนึ่งหรือสอง format
- [ ] ออกแบบ warning / failure state สำหรับ folder access, save error และ partial save
- [x] Final lock Stage 2H ที่ `stage2h-save-export-v0-3.html`
- [x] ทำ review checkpoint และ acceptance gate ของ normal save path ก่อนเริ่ม Stage 3

Acceptance check: ผู้ใช้เลือก Numbers, CSV หรือทั้งสองอย่างได้ เข้าใจว่าจะได้ไฟล์อะไร และเห็นผลสำเร็จใน normal save path; warning / failure states ยังคงเป็น open design item ก่อน export integration เต็มรูปแบบ

Priority: Must

## Stage 2 Exploration A: Fixed Analog Interface

Status: Discarded — Fixed Analog exploration is not part of the active design direction

Goal: สำรวจแนวทาง fixed analog interface ที่มี chassis และ control ตายตัว โดยให้ monitor เป็นพื้นที่หลักที่เปลี่ยน state และไม่เปลี่ยน final lock เดิมจนกว่าจะมี exploration lock ใหม่

Design direction: ยึด visual language เดิมของ MetaNotes — compact floating app, silver-gray hardware, charcoal monitor, restrained orange accent, green pass และ red blocking error

- [x] สรุป fixed control inventory และแบ่งเป็น navigation, primary action, utility, preset และ settings
- [x] สรุปการ reuse Main Action ข้าม Add Files, Columns & Mapping, Q, Generate & Verify และ Export
- [x] สรุป export behavior ใหม่: export Numbers + CSV พร้อมกัน และเปิด folder picker ที่ source folder เป็นค่าเริ่มต้น
- [x] สร้าง control map v0.1 (`stage2-fixed-analog-control-map-v0-1.md`)
- [ ] Review และ approve control map
- [x] สร้าง HTML prototype v0.1 ของ fixed chassis และ monitor states (`stage2-fixed-analog-v0-1.html`)
- [x] สร้าง HTML prototype v0.2 แบบ versioned: ปรับ title-bar menu ให้เป็น hardware control ที่กลมกลืนกับ chassis โดยคง v0.1 ไว้สำหรับย้อนกลับ (`stage2-fixed-analog-v0-2.html`)
- [x] สร้าง HTML prototype v0.3 แบบ versioned: ตัด Choose folder monitor state, ให้ Export เรียก folder picker โดยตรง, เพิ่ม breathing space, แยก button hierarchy และเติม orange active action (`stage2-fixed-analog-v0-3.html`)
- [x] สร้าง HTML prototype v0.4 แบบ versioned: ล็อกสีปุ่มแบบ analog, ย้าย Back ไปคู่กับ Main Action ด้านขวา, เพิ่ม speaker grille และตัด scan line จาก monitor (`stage2-fixed-analog-v0-4.html`)
- [x] สร้าง button study แบบแยกจาก chassis จำนวน 10 แบบ เพื่อ review ความรู้สึกตอนกดโดยเฉพาะ (`stage2-fixed-analog-button-study-v0-2.html`)
- [x] สร้าง button study v0.3 แบบ versioned: ปรับสัดส่วนปุ่มให้หลากหลายขึ้นตาม ref และทำ Option 03 ให้ recessed/แบนขึ้น (`stage2-fixed-analog-button-study-v0-3.html`)
- [x] สร้าง HTML prototype v0.5 แบบ versioned: integrate ภาษา Option 03 ให้ Main Action เป็น charcoal recessed แบบแบน, ลดขนาดปุ่มรองตามลำดับความสำคัญ และเพิ่ม label เหนือปุ่มหลัก (`stage2-fixed-analog-v0-5.html`)
- [x] Discard exploration ทั้งชุดตามคำสั่ง Head of Design; v0.1–v0.5 และ button study v0.1–v0.3 เก็บไว้เป็นประวัติ/rollback เท่านั้น ไม่ใช่ source of truth และไม่ใช้แทน final lock เดิม
- [x] เริ่ม Fixed Analog exploration ใหม่เป็น ref-copy v0.1 โดยแปลโครงจอดำ, speaker grille, control deck, fader, knobs, divider และปุ่มหลายขนาดจาก reference ลงในฟังก์ชัน MetaNotes (`stage2-fixed-analog-v0-1-refcopy.html`)
- [x] สร้าง ref-copy v0.2 แบบ versioned: ตัดปุ่มที่ซ้ำหรือไม่จำเป็นออก เหลือ Add Column, Preset, Save Preset, Settings, Back และ Main Action; ปรับปุ่มเป็น flat hardware face แบบ solid surface และขอบบางตาม reference (`stage2-fixed-analog-v0-2-refcopy.html`)
- [x] Discard ref-copy exploration v0.1 และ v0.2 ตามคำสั่ง Head of Design; ไม่ใช้เป็น source of truth และไม่เปลี่ยน final lock เดิม
- [ ] ทดสอบ state switching, inactive controls และ export flow
- [ ] สรุป acceptance gate และตัดสินใจว่าจะสร้าง exploration lock หรือไม่

Acceptance check: fixed chassis คงรูปตลอด workflow, monitor อธิบาย state ได้ชัด, Main Action ใช้ซ้ำได้โดยไม่ทำให้ user สับสน และ final lock เดิมยังไม่ถูกเปลี่ยนโดยอัตโนมัติ

Priority: Should

## Stage 3: Swift App Foundation

Status: Complete — native shell, state routing, file boundary, local configuration, and CSV normal save boundary are in place

Goal: สร้าง native macOS shell ตาม HTML design ที่ล็อกแล้ว

- [x] สร้าง SwiftUI app shell ที่สะท้อน Stage 2H final lock (`MetaNotesApp/`)
- [x] เพิ่ม file importer และ drag-and-drop boundary
- [x] เพิ่ม output save flow สำหรับ CSV normal path (Numbers export อยู่ใน Stage 5)
- [x] วาง domain model สำหรับ source rows, target columns, mappings และ issues
- [x] วาง state model สำหรับ import session และ validation status
- [x] วาง local configuration สำหรับ template path และ mapping preferences
- [x] เชื่อม UI กับ state โดยยังไม่เปลี่ยน behavior ที่ล็อกไว้

Acceptance check: app shell เปิดใช้งานได้และ flow หลักตรงกับ HTML prototype

Priority: Must

## Stage 4: Import, Mapping, Validation, and Sorting

Status: Complete — data engine, blocking-issue gate, auto-detection, and production-fixture validation are complete

Goal: ทำ data engine ที่ตรวจสอบได้และไม่สูญเสียข้อมูลต้นทาง

- [x] สร้าง CSV parser ที่รักษา raw string values
- [x] ตรวจ headers และสร้าง mapping preview
- [x] auto-detect clip/file name header และเทียบ common raw headers แบบ exact match ก่อน
- [x] เพิ่ม approved semantic suggestions สำหรับ Clip Name, White Balance, Native Resolution, Camera Tilt, Camera Roll และ Native ISO โดยคง blank state เมื่อกำกวม
- [x] รองรับการเปลี่ยน target column ก่อน fill
- [x] ตรวจ duplicate full clip names ข้ามทุก input files และเปรียบเทียบค่าของ duplicate rows ตาม columns ที่ใช้ validation
- [x] parse camera letter, roll number และ clip number
- [x] sort camera A–Z → roll → clip
- [x] auto-fill Camera Name, Camera Angle และ Q
- [x] ตรวจ row count, source coverage และ unmapped required values
- [x] แสดง blocking issues ก่อนอนุญาตให้ export

Acceptance check: fixture tests ครอบคลุม A, B, I และ camera letters อื่น ๆ พร้อมกรณี duplicate rows ที่ต่างกัน, duplicate rows ที่ exact match 100% แล้ว dedupe เหลือ row เดียว, และชื่อคลิป parse ไม่ได้

Priority: Must

## Stage 5: Template Fill and Production Export

Status: Complete — template fill, Numbers/CSV export, round-trip validation, and overwrite protection are complete

Goal: เชื่อม data engine กับ Numbers template และสร้าง output จริง

- [x] S5-T01: duplicate template ก่อนเริ่มเขียน และตรวจ title/header/VFX structure ทุกครั้ง
- [x] S5-T02: วาง write boundary สำหรับเติมข้อมูลลง table เดิม โดยรักษา VFX และ column structure
- [x] S5-T03: สร้าง `.numbers` output
- [x] S5-T04: export `.csv` ผ่าน Numbers workflow ที่กำหนด
- [x] S5-T05: รักษา title row `Shot Notes X Shot Log v4`
- [x] S5-T06: ทำ round-trip validation ก่อนแสดง success
- [x] S5-T07: ป้องกันการ overwrite input files และ template ต้นฉบับ

Acceptance check: output Numbers และ CSV เปิดใน Numbers/Shot Notes X ได้ และผ่าน 100% comparison กับ expected records

Priority: Must

## Stage 6: Compatibility QA and Release Readiness

Status: Complete — S6-T01 ถึง S6-T08 ปิดตาม scope; known limitations และ compatibility matrix ถูกบันทึกแล้ว; external distribution เป็น optional/deferred ตาม Internal Use / Open Source scope

Goal: ทำให้ workflow พร้อมใช้งานจริงกับไฟล์ production ที่หลากหลาย

- [x] S6-T01: สร้าง compatibility matrix ของ Numbers 14.5 และ v13-origin reference โดย defer actual v13.0 runtime test
- [x] S6-T02: ทดสอบ template ที่มี row count สูงขึ้นบน Numbers 14.5 และตรวจ round-trip ครบทุก cell
- [x] S6-T03: ทดสอบ camera A–Z และชื่อคลิปหลายรูปแบบ พร้อมยืนยันลำดับ camera → roll → clip
- [x] S6-T04: ทดสอบ duplicate, missing header, blank source, malformed filename และ source-file permission errors
- [x] S6-T05: ทดสอบ Numbers automation permission และ Numbers ไม่ติดตั้งด้วย preflight และ controlled failure simulation
- [x] S6-T06: ตรวจ performance ของ import และ export และบันทึก baseline ของ Swift กับ Numbers 14.5
- [x] S6-T07: ตรวจ code signing, notarization และ app distribution; release blockers ถูกบันทึกและยังไม่ claim ว่าพร้อมแจกจ่าย
- [x] S6-T08: สรุป known limitations และ compatibility matrix; แยก deferred scope, watchpoints และ distribution blockers ชัดเจน

Acceptance check: ไม่มีข้อมูลผิดเงียบ ๆ, ทุก blocking issue แสดงชัดเจน และ release build ผ่าน regression suite

Priority: Must

## Roadmap Adjustment Rule

ถ้า Stage 1 พบว่า Numbers automation ไม่สามารถรักษา data fidelity หรือ template compatibility ได้ จะหยุดก่อน Stage 2/3 เพื่อปรับ technical approach ร่วมกัน เพราะข้อจำกัดนี้กระทบ architecture ทั้งระบบ

## Historical Next Move (superseded)

Stage 1 compatibility spike ผ่านบน Numbers 14.5 ทั้ง template ปัจจุบันและ v13-origin reference แล้ว; actual Numbers v13.0 runtime test ถูก defer ออกจาก current release scope ตาม approved decision. Stage 2C Add Files ถูกล็อกเป็น Option 3 Monitor Split v0.13 แล้ว. Stage 2D Review Files ถูกล็อกที่ v1.9 โดยใช้ v0.7 เป็น base row treatment และ v1.2 เป็น error issue reference. Stage 2E Columns & Mapping ถูกล็อกที่ v1.5 แล้ว. Stage 2F Q & Auto-fill ถูกล็อกที่ Alternate A (`stage2f-q-autofill-v0-4.html`) แล้ว. Stage 2G Generate & Verify ถูกล็อกที่ `stage2g-generate-verify-v0-11.html` แล้ว. Stage 2H Save & Export normal path ถูกล็อกที่ `stage2h-save-export-v0-3.html` แล้ว. Fixed Analog exploration ทั้งชุดถูก discard และไม่เปลี่ยน final lock เดิม. Stage 3 ปิดแล้ว. Stage 4 ปิดแล้วหลังผ่าน production-fixture validation. Stage 5 ปิดแล้วหลัง S5-T01 ถึง S5-T07 ผ่าน. Stage 6 ปิดแล้วหลัง S6-T01 ถึง S6-T08 ผ่านตาม scope ที่ปรับแล้ว โดยผลสรุปอยู่ใน `STAGE6_COMPATIBILITY_MATRIX.md` และ `STAGE6_KNOWN_LIMITATIONS.md`; Stage 7 ปิดแล้วหลัง S7-T01 ถึง S7-T04 และ acceptance matrix ผ่าน. Stage 8 เดินถึง S8-T05 แล้ว โดยมี workflow สำหรับ signing/archive/notarization พร้อม fail-closed preflight แต่ execution ยังติด credential blocker งานถัดไปคือ S8-T06 เพื่อประเมิน artifact และ Gatekeeper limitation

## Stage 7: Failure-State Design Closure (Proposed)

Status: Complete — S7-T01 ถึง S7-T04 ผ่าน; failure-state design ถูกปิดและบันทึกเป็น anchors แล้ว; Swift integration ยังไม่เริ่ม

Goal: ปิด design และ behavior contract ของ state ที่ยังเปิดอยู่ โดยรักษา normal path และ final visual anchors ของ Stage 2C–2H เดิม

- [x] S7-T01: ทำ state inventory ของ Generate & Verify และ Save & Export จาก lock, HTML anchors และ Swift behavior ปัจจุบัน
- [x] S7-T02: ออกแบบ blocking error / warning state ของ Generate & Verify และกำหนดข้อมูลที่ผู้ใช้ต้องเห็น; เก็บเป็น proposed artifact ยังไม่ final lock
- [x] S7-T03: ออกแบบ folder access, save error และ partial save state ของ Save & Export; เก็บเป็น proposed artifact ยังไม่ final lock
- [x] S7-T04: ทำ acceptance matrix และ final design checkpoint สำหรับ failure states ทั้งหมด; design anchors พร้อมสำหรับ Swift integration

Acceptance check: ทุก failure state ที่อยู่ใน scope มี visual anchor, trigger, blocking rule, recovery path และข้อความที่ approve แล้ว; normal path ไม่ถูกเปลี่ยนโดยอ้อม

Priority: Must

## Stage 8: Swift Failure-State Integration and macOS Distribution (Proposed)

Status: Complete for Internal Use / Open Source — S8-T01 ถึง S8-T06 ผ่านตาม implementation/assessment scope; external signing/notarization เป็น optional future path

Goal: นำ failure-state design ที่ approve แล้วเข้า Swift อย่าง explicit และสร้าง local macOS artifact ที่ใช้ภายในได้ โดยไม่ผูกงานปัจจุบันกับ external distribution credentials

- [x] S8-T01: ออกแบบ Swift state model และ integrate Generate & Verify / Save & Export failure states ตาม acceptance matrix
- [x] S8-T02: เพิ่ม regression tests สำหรับ error mapping, retry, destination failure, partial-save และไม่แสดง success ก่อน verify ครบ
- [x] S8-T03: ทำ packaging boundary ระหว่าง Swift Package executable, `.app` bundle, `Info.plist` และ entitlements
- [x] S8-T04: สร้าง `.app` bundle และ launch metadata โดยคง build/test workflow เดิมให้ใช้งานได้
- [x] S8-T05: เพิ่ม signing, archive และ notarization workflow พร้อมระบุ credential และ Apple Developer dependency; เก็บไว้เป็น optional future path
- [x] S8-T06: ตรวจ distribution artifact ด้วย Gatekeeper assessment และบันทึกข้อจำกัดของ environment; ไม่ใช่ blocker สำหรับ internal use

Acceptance check: failure states ตรงกับ accepted design anchors และ regression suite ผ่านก่อน; จากนั้นได้ `.app` artifact ที่ launch ได้, metadata ครบ และ local smoke ผ่าน; signing/notarization เป็น optional future path และห้ามอ้างว่า external distribution-ready หากยังไม่มีหลักฐานจริง

Priority: Must

## Current Next Move

Stage 8 และ Stage 9 ปิดแล้วตาม Internal Use / Open Source scope; Stage 10 กำลังทำ internal team distribution package สำหรับ trusted team 2–3 คน โดยไม่ใช้ Developer ID certificate หรือ notarization

## Stage 9: Release Candidate and Handoff

Status: Complete for Internal Use / Open Source — S9-T01 ถึง S9-T07 ผ่านตาม scope; external signing/notarization ไม่ใช่ prerequisite ของ stage นี้

Goal: ยืนยันว่า build ที่จะส่งต่อยังรักษา data fidelity, locked workflow และ failure-state behavior ครบถ้วน พร้อมผ่าน packaging และ visual QA gate ก่อน release 1.0

- [x] S9-T01: รัน end-to-end production fixture ตั้งแต่ Add Files ถึง Save / Export — ผ่านด้วย A/B/I fixture, auto-detect `Name`, raw 100%, 221/221 แถว, 32 คอลัมน์ และ Save 2 files สำเร็จเป็น Q06
- [x] S9-T02: รัน compatibility, failure-state และ overwrite-protection regression matrix บน release artifact — `swift test` ผ่าน 60/60, release `.app` launch ได้ และ automated protection matrix ผ่านครบ
- [x] S9-T03: ตรวจ release notes, known limitations และ operator handoff ให้ตรงกับหลักฐานจริง — เอกสาร release candidate และ handoff สอดคล้องกับ artifact และ limitations ที่ตรวจพบ
- [x] S9-T04: ตรวจหน้าตาแอปจริงบน macOS ก่อน release 1.0 — Head of Design อนุมัติครบหก workflow surfaces และสถานะสำคัญ; บันทึกไว้ใน `STAGE9_VISUAL_QA.md`
- [x] S9-T05: ให้ Head of Design ทดสอบระบบด้วยตัวเองหลัง visual QA — user-led corrections were confirmed and Head of Design explicitly approved proceeding to S9-T06 on 2026-12-14.
- [x] S9-T06: เพิ่ม app icon ให้กับ `.app` และตรวจ packaging metadata — approved Option 2 อยู่ใน bundle, ผู้ใช้ตรวจ fresh `.app` แล้ว และไม่มีการเปลี่ยน behavior ของแอป
- [x] S9-T07: ทำ final release checkpoint และระบุสถานะพร้อมใช้งานจริงหรือ blocker ที่เหลือ — ปิดเป็น Internal Use / Open Source release candidate เมื่อ 2026-12-14

Acceptance check: release candidate ผ่าน regression matrix, ไม่มี data loss หรือ silent normalization, เอกสาร handoff สอดคล้องกับ artifact ที่ตรวจจริง, visual QA ผ่าน, Head of Design ทดสอบระบบจริงและอนุมัติ, app icon ถูกฝังใน bundle และ final release checkpoint ผ่านก่อน release 1.0

Priority: Must

### S9-T02 Evidence

- Completed: `swift test` passed `60/60` with `0 failures`, including failure mapping, retry policy, row-loss/unmapped-column blocking, source/template/output collision protection, and save-success gating.
- Completed: `Packaging/build-app.sh` produced `MetaNotesApp/dist/MetaNotesApp.app`; the fresh release artifact launched on the current arm64 machine.
- Passed: The release artifact walked the production A/B/I fixture through Add Files, Review Files, Columns & Mapping, Q & Auto-fill, and Generate & Verify; the visible result was raw `100%`, `221 / 221` rows, `32` columns, duplicate `Ready`, and sort order `A–Z / roll / clip`.
- Verified: Existing `Brief/Shot Log Q06.numbers` and `Brief/Shot Log Q06.csv` remained unchanged after the collision-check attempt; no UI save was forced when the native folder chooser stopped responding to CUA selection.
- Limitation: Manual collision confirmation could not be completed because the macOS native folder chooser did not expose a selectable destination through the UI automation surface. This is recorded as an environment limitation; the automated overwrite-protection tests remain passing.
- Evidence: `MetaNotesApp/dist/MetaNotesApp.app`, `MetaNotesApp/Tests/MetaNotesAppTests/WorkflowStoreTests.swift`, `Brief/Shot Log Q06.numbers`, and `Brief/Shot Log Q06.csv`.

### S9-T03 Evidence

- Completed: Created and checked `STAGE9_RELEASE_NOTES.md` for the approved Internal Use / Open Source scope.
- Completed: Created and checked `STAGE9_OPERATOR_HANDOFF.md` with prerequisites, normal workflow, blocking remediation, reporting requirements, and known limitations.
- Updated: Added a supersession note to `STAGE6_KNOWN_LIMITATIONS.md` so the Stage 9 release documents are the current source for release-candidate limitations while the Stage 6 record remains historical.
- Verified: The release notes match the tested arm64 artifact, version `0.1.0` build `1`, `60/60` tests, and the production fixture result of raw `100%`, `221 / 221` rows, and `32` columns.
- Confirmed: No Swift behavior or locked workflow was changed in S9-T03.

### S9-T04 Evidence

- Historical preliminary evidence: Opened `MetaNotesApp/dist/MetaNotesApp.app` and visually inspected the real macOS app shell and workflow surfaces.
- Superseded: The preliminary walkthrough is not Head of Design approval and cannot close S9-T04.
- Current status: App-only interface blueprint work is now the active correction prerequisite; the blueprint must cover all six locked interfaces before Swift geometry changes resume.
- Recorded: The missing app icon is intentionally deferred to `S9-T06` and is not a visual QA blocker for this task.
- Evidence: `STAGE9_VISUAL_QA.md`, `STAGE9_T04_APP_INTERFACE_BLUEPRINT.md`, and the six locked Stage 2C–2H HTML anchors.

### S9-T04 User-led Correction Checkpoint

- [x] Phase 0: App Shell — approved by Head of Design; native app boundary, lock-based dimensions with 30% scale, single design bar, traffic-light placement/actions, removed footer, and 40/60 Add Files shell proportion are locked.
- [x] Blueprint track: define app-only geometry and component bible for all six locked interfaces before changing Swift layout; all six previews confirmed by Head of Design.
- [x] Blueprint 1: Add Files — app-window is the 100% reference frame; geometry and component rules are recorded in `STAGE9_T04_APP_INTERFACE_BLUEPRINT.md`, with visual preview in `stage9-t04-add-files-app-only-blueprint-v0-1.html`; confirmed by Head of Design.
- [x] Blueprint 2: Review Files — app-only geometry, rows, inline issue state, and interaction boundaries are recorded; preview `stage9-t04-review-files-app-only-blueprint-v0-1.html`; confirmed by Head of Design.
- [x] Blueprint 3: Columns & Mapping — record app-only geometry, mapping rows, dropdown, and validation states; preview `stage9-t04-columns-mapping-app-only-blueprint-v0-1.html`; confirmed by Head of Design, including mini-panel size and source drop-field ratio.
- [x] Blueprint 4: Q & Auto-fill — record app-only geometry, optional Q input, and auto-fill presentation; preview `stage9-t04-q-autofill-app-only-blueprint-v0-1.html`; confirmed by Head of Design.
- [x] Blueprint 5: Generate & Verify — record app-only geometry, verification summary, and ready / passed states; preview `stage9-t04-generate-verify-app-only-blueprint-v0-1.html`; confirmed by Head of Design.
- [x] Blueprint 6: Save / Export — record app-only geometry, format controls, destination, and save states; preview `stage9-t04-save-export-app-only-blueprint-v0-1.html`; confirmed by Head of Design.
- [x] P1: Add Files visual fidelity — confirmed by Head of Design after the Add Files empty/files-added visual corrections.
- [x] P2–P5: Review Files, Columns & Mapping, Q & Auto-fill, Generate & Verify, and Save / Export visual fidelity — approved by Head of Design against the final locks and app-only blueprints.
- [x] Final S9-T04 approval — explicitly confirmed by Head of Design on 2026-12-12.

### S9-T04 P1 Geometry-First Mini Roadmap

- Added: `STAGE9_T04_P1_MINI_ROADMAP.md` เป็นลำดับทำงานใหม่สำหรับ geometry-first implementation
- Added: `STAGE9_T04_GEOMETRY_CONTRACT.js` เป็น canonical target geometry ของ app-only frame
- Implemented: Blueprint previews ทั้ง 6 โหลด contract และ sync app frame จากค่า base/native เดียวกัน
- Implemented: Static target panel geometry ใน 5 previews ผูกกับ contract; Add Files คง live DOM measurement ตาม lock
- Verified: `STAGE9_T04_GEOMETRY_PARITY_MATRIX.html` ผ่าน `6 interfaces / 52 geometry values / 0 failures`
- Implemented: เพิ่ม `MetaNotesApp/Sources/MetaNotesApp/AppGeometry.swift` และย้าย Add Files panel placement ไปใช้ explicit native rects ที่ derive จาก base contract
- Implemented: rollout surface geometry และ locked content inset ให้ Columns & Mapping, Q & Auto-fill, Generate & Verify และ Save / Export; Review Files ใช้ Add Files outer geometry ตาม lock
- Verified: Swift package compile ผ่าน, focused smoke test ผ่าน `1/1`, และ `MetaNotesApp/dist/MetaNotesApp.app` release build สำเร็จ
- Verified: เพิ่ม `MetaNotesAppTests/AppGeometryTests.swift` และ geometry assertions ผ่าน `5/5`
- Verified: ไม่พบ `GeometryReader` ใน `ContentView.swift` หลัง rollout
- Limitation: full `swift test` รอบนี้ build ผ่านแต่ xctest ไม่คืนผลหลังเริ่ม test runner จึงหยุด process; ไม่พบ test failure output และ focused smoke test ผ่าน
- Locked rule: ค่า base ที่ยืนยันแล้วเป็น source of truth; native derive ด้วย `1.3`; live measurement เป็น diagnostic เท่านั้น
- Phase status: Phase 3 และ Phase 4 เสร็จแล้ว; Phase 5 ยังไม่เริ่มและรอ confirmation
- Phase status: Phase 3 และ Phase 4 เสร็จแล้ว; Phase 5 active และรอคำสั่งตรวจ surface/action แรก

### S9-T04 Phase 5 Add Files Geometry Correction

- Reported: Head of Design identified that the Drop zone top and bottom edges did not align with the locked monitor envelope.
- Root cause: the app-only bible, JS contract, and Swift contract inherited an incorrect Drop zone vertical rect; parity tests validated consistency against the wrong target instead of lock alignment.
- Corrected: Drop zone vertical envelope remains `y64.44 / 331.46`; its horizontal rect is now corrected from the lock's 40% drop column to base `x14.17 / width174.06`, with native `x18.42 / width226.28` at `1.3×`. It aligns with File panel top and Next panel bottom.
- Root cause confirmed: the previous horizontal conversion used `7%` of the full app width (`506`) instead of `7%` of the Drop column width (`202.40`), producing an overly narrow panel and an incorrect left origin.
- Updated: `STAGE9_T04_APP_INTERFACE_BLUEPRINT.md`, `STAGE9_T04_GEOMETRY_CONTRACT.js`, `stage9-t04-add-files-app-only-blueprint-v0-1.html`, `AppGeometry.swift`, and `AppGeometryTests.swift`.
- Verified: alignment assertions passed, geometry tests passed `5/5`, HTML scripts passed, and release `.app` rebuilt successfully.
- Pending: Head of Design visual recheck of the corrected Add Files surface.

### S9-T04 Phase 5 Files-added State Correction

- Requested: Head of Design moved the review to the Add Files files-added state and identified four corrections: passed file status must use `✓`, remove `×` must remain immediately after the filename, Next must use orange/green indicator semantics without a disabled empty-state appearance, and the right edge of the dot pattern must retain full circles.
- Implemented: Swift now renders passed rows with a green checkmark, keeps hover-revealed remove after the filename, derives Next indicator color from empty/pending/error/passed state, keeps empty Add Files visually active while preserving the store gate, and clips dot drawing to full-circle bounds.
- Updated: `MetaNotesApp/Sources/MetaNotesApp/ContentView.swift` and `STAGE9_T04_APP_INTERFACE_BLUEPRINT.md`.
- Verified: focused geometry and workflow tests passed `7/7`; release `.app` rebuilt; real artifact showed `FILES / 3`, three green checkmarks, green Next indicators, and an un-cropped right dot edge using the A/B/I CSV fixtures.
- Pending: Head of Design visual decision on this files-added surface; S9-T04 remains open.

### S9-T04 Phase 5 Files-added Visual Fidelity Correction

- Requested: Head of Design identified that the remove control color did not match the lock,
  file rows changed height/position on hover, and the Next control appeared too flat.
- Root cause: the remove button was conditionally inserted only on row hover and used an oversized
  font, so its appearance changed the row's layout; the Next control reused a generic button style
  without the Stage 2D raised hardware edge treatment.
- Implemented: every file row now reserves the lock-sized `7 × 7` remove slot; the control is
  hidden with opacity until row hover, uses the lock neutral color, and turns orange only on the
  control hover. Filename/text baseline, row height, and status position remain fixed.
- Implemented: Add Files Next now uses a dedicated lock-derived hardware button style with silver
  face, `3px` radius, border, top highlight, bottom inset edge, subtle downward shadow, and the
  locked `11px` bold arrow treatment. Other primary actions are unchanged.
- Pending: rebuild and Head of Design visual recheck of the files-added surface; S9-T04 remains open.

### S9-T04 Phase 5 Row Hover and Typography Correction

- Requested: Head of Design asked for the locked hover overlay on each file row and a recheck of
  the `Drop source sheets` font.
- Root cause: the Swift row only rendered its divider and had no Stage 2D hover surface; the
  drop title used SwiftUI's rounded medium face while the lock uses the sans stack.
- Implemented: hovered rows now render the lock overlay treatment — `rgba(236,239,240,.07)`
  surface wash, `1px` top highlight, and `1px` lower dark inset edge — without changing layout.
- Implemented: `Drop source sheets` now uses the available lock fallback `Avenir Next` in regular
  weight with the lock's `-0.06em` tracking. No geometry or workflow behavior changed.
- Pending: rebuild and Head of Design visual recheck; S9-T04 remains open.

### S9-T04 Phase 5 Add Files Visual Approval

- Confirmed: Head of Design approved the current Add Files interface after the shell, geometry,
  typography, row hover, remove control, status, indicator, dot pattern, and Next control corrections.
- Locked: Add Files is approved for both empty and files-added states at the native `130%` shell.
- Updated: `.codex/locks/metanotes-lock.md` with the durable visual lock and design-version anchor.
- Status: Add Files visual fidelity is complete; S9-T04 Phase 5 remains active for the next
  user-requested interface and S9-T05 remains blocked until full S9-T04 approval.

### S9-T04 Phase 5 Review Files Transition

- Started: Head of Design requested the next interface after confirming Add Files.
- Active surface: Add Files inline validation state, based on `stage2d-add-files-inline-validation-v1-9.html`.
- Boundary: Review Files remains an internal workflow state rendered inside the existing File panel; it is not a separate visible app shell or page.
- Boundary: user-directed actions only; do not import files, advance, or approve the surface automatically.

### S9-T04 Phase 5 Inline Validation and Row Selection Correction

- Requested: Head of Design clarified that dropped files must be reviewed automatically in the
  background; passed files show green status, failed files show an issue, and Next must remain
  non-green and gated when a blocking issue exists. The whole file row must be selectable.
- Root cause: automatic validation already ran after drop, but the issue detail was rendered only
  when `currentStep == .reviewFiles`, and the selection action was attached only to the filename
  group.
- Implemented: blocking review detail now appears inline in the existing Add Files File panel,
  Next is disabled while any source blocking issue exists, and tapping anywhere in a file row
  selects that file while preserving the independent remove control.
- Implemented: `Add Files → Next` now advances directly to `Columns & Mapping` when every source
  file has passed automatic validation; `Review Files` remains an internal inline state rather
  than a visible workflow stop.
- Scope: no new visible Review Files page or shell; geometry and locked visual direction remain
  unchanged.
- Pending: rebuild and Head of Design visual recheck of the requested inline validation state.

### S9-T04 Phase 5 Add Files Inline Validation Confirmation

- Confirmed: Head of Design accepted the corrected Add Files validation behavior and requested the next interface.
- Confirmed: passed files show green status after automatic validation, blocking files keep the issue state, and the full file row is selectable.
- Confirmed: when all source files pass, Next advances directly to Columns & Mapping; Review Files remains an internal inline state and is not a visible workflow stop.
- Active next surface: Columns & Mapping, based on `stage2e-columns-mapping-v1-5.html` and the confirmed app-only Blueprint 3.
- Boundary: user-led visual QA only; do not import files, advance, or approve the next surface automatically.

### S9-T04 Phase 5 Columns & Mapping Visual Correction

- Requested: Head of Design reported that the native Columns & Mapping surface did not resemble the Stage 2E lock.
- Root cause: Swift reused the generic `Foundation Surface`, adding an unล็อกed header/footer and rendering mapping rows with generic SwiftUI controls instead of the locked mapping surface, mini-panel rows, drag handles, source field, preset control, and lower action seam.
- Implemented: Columns & Mapping now has its own lock-shaped app-only surface using the confirmed mapping geometry, fixed `165px × 1.3` column list, scaled mini-panel rows, lock-style source mapping controls, visible drag handles, preset control, Add New Column action, and lock-style Continue control.
- Implemented: advancing from a fully passed Add Files state now loads the bundled default Shot Log template before presenting the mapping surface; exact source-header matches remain automatic and unmatched fields remain user-selectable.
- Implemented: the release packaging script now bundles `Brief/Shot Log Template.numbers` as a file resource and validates it with a file check before creating the app.
- Scope: mapping logic, exact-header matching, required-column protection, and raw metadata rules remain unchanged.
- Pending: rebuild/restart and Head of Design visual recheck of Columns & Mapping; no approval inferred from engineering tests.

### S9-T04 Phase 5 Columns & Mapping Lock Parity Correction

- Requested: Head of Design identified remaining drift in the source dropdown, row material,
  Continue control, preset field, and preset menu direction.
- Implemented: replaced the native SwiftUI source `Menu` with a lock-style custom mini-panel
  dropdown whose menu opens downward and whose field/options receive an orange hover treatment.
- Implemented: mapping rows now use the Stage 2E analog treatment with gradient material, inset
  highlight, lower shadow, border, and restrained outer lift instead of a flat solid fill.
- Implemented: Columns & Mapping Continue now reuses the Add Files raised hardware button treatment
  without Add Files indicator lights.
- Implemented: preset field and menu now use lock-style outer border plus inner highlight material,
  and the menu is explicitly anchored below the field.
- Verified: Swift release compile passed, `swift test` passed `65/65`, release packaging succeeded,
  and the bundled default template is present.
- Pending: fresh real-app Columns & Mapping loaded-state visual recheck by Head of Design; no
  visual approval inferred from engineering evidence.

### S9-T04 Phase 5 Columns & Mapping Interaction Correction

- Requested: dropdown menus must float above the row layer, only one dropdown may be open at a
  time, preset selection must remain fixed while its menu opens downward, remove hover must turn
  orange, and columns must reorder vertically according to the lock.
- Implemented: preset and source dropdowns now share one surface-level open-state owner; opening one
  closes the other, and the menus use top-layer overlays anchored below their fixed fields.
- Implemented: removable `×` controls now change to the locked orange hover treatment.
- Implemented: mapping rows now connect SwiftUI drag/drop to the existing `moveOutputColumn` store
  operation, preserving required/system-generated protections.
- Verified: release compile passed, `swift test` passed `65/65` including output-column reorder
  coverage, release packaging succeeded, and the default template remains bundled.
- Pending: user-led real-app visual and interaction recheck; no approval inferred from engineering
  evidence.

### S9-T04 Phase 5 Columns & Mapping Runtime and Dropdown Correction

- Reported: dropping source files briefly surfaced a Numbers window; source dropdown menus clipped
  their final option; preset menu material did not match the solid lock panel; drag was not starting
  from the visible four-dot handle; and source options needed an explicit real-header check.
- Root cause: automatic template inspection used JXA `Numbers.open(...)` without controlling the
  application frontmost state; the dropdown lived inside the clipped column scroll layer; the drag
  provider was attached to the whole row instead of the handle; and the menu material used the
  analog overlay modifier instead of the lock's solid silver panel.
- Implemented: Numbers template inspection now moves Numbers behind the MetaNotes surface, closes
  the temporary document, quits only an app instance it started, and restores prior frontmost state
  when Numbers was already running.
- Implemented: drag starts from the visible four-dot handle, while row drop targets call the existing
  `moveOutputColumn` operation; source options continue to derive from `session.sourceHeaders`, which
  are populated from the imported source files.
- Implemented: source menus use a scrollable max-height panel and the outer column scroll layer no
  longer clips floating menus on macOS 14+; preset menu uses an opaque solid silver lock panel.
- Verified: authoritative Numbers read, Swift build, and `swift test` passed `65/65`; release
  packaging succeeded and the default template remains bundled.
- Pending: clean real-app drop and Columns & Mapping interaction recheck by Head of Design.

### S9-T04 Phase 5 Columns & Mapping Direction Reset

- Reported: the previous correction made the full output column list escape the locked seven-row
  viewport; the source menu was still not a true boundary-level floating menu; preset material still
  read as translucent; and Numbers continued to flash after a source drop.
- Root cause: `scrollClipDisabled` was applied to the outer output list instead of only solving the
  dropdown layer, and the source menu remained embedded inside each row. Numbers' frontmost state
  did not hide the window created by `open()`.
- Corrected: restored the fixed `165px` column list viewport and moved source dropdown rendering to
  a `ColumnsMappingBoundary` overlay driven by field anchors; the menu now has its own solid panel,
  scrolls independently up to the app-bottom budget, and no longer changes or reveals output rows.
- Corrected: preset menu uses an opaque silver panel without the analog translucent overlay treatment.
- Corrected: Numbers JXA now opens the template with `withProperties: { visible: false }`, closes the
  temporary document, quits only an instance it started, and restores the prior frontmost state.
- Verified: Swift build passed, `swift test` passed `65/65`, release packaging succeeded, and the
  default template remains bundled.
- Pending: clean real-app drop and Columns & Mapping loaded-state visual recheck by Head of Design.

### S9-T04 Phase 5 Columns & Mapping Clean Artifact Recheck

- Observed: the previously open app was an older artifact and still displayed output rows beyond
  the locked seven-row viewport; it was not valid evidence for the corrected source tree.
- Corrected: rebuilt `MetaNotesApp/dist/MetaNotesApp.app` from the current source and relaunched a
  fresh release process.
- Verified: the fresh artifact opens in the expected Add Files empty state; no file was imported
  and no workflow action was performed by the assistant.
- Verified: the bundled default `Shot Log Template.numbers` resource is present. The current
  source contains the hidden-open Numbers JXA path and the fixed `165px` output-list viewport.
- Limitation: the current `swift test` runner built successfully but did not return test output in
  this environment and was stopped; the prior authoritative run remains `65/65` passed. Real-app
  verification of the loaded Columns & Mapping state remains user-led and pending.

### S9-T04 Phase 5 Columns & Mapping Interaction Repair

- Requested: Head of Design reported that the preset menu was still visually translucent, source
  selection did not visibly commit, outside clicks did not dismiss the menu, the source menu needed
  an app-bottom margin, and dragging from the visible handle still did not reorder columns.
- Root cause: popup content and dismissal were split across nested overlays; the transparent
  dismissal layer did not reliably receive pointer input; source-menu height was bounded by the
  mapping boundary rather than the app body; and reorder depended on macOS `onDrag/onDrop` events
  attached to a Canvas handle.
- Corrected: preset and source menus now render in one boundary-level top layer with a hit-tested
  outside-dismiss surface; preset uses an opaque silver compositing group; source selection calls
  the existing `setOutputColumnSource` owner; source menu height is calculated against the native
  app-body bottom with an explicit margin; and reorder uses a direct drag gesture on the handle,
  moving rows by the locked row stride through `moveOutputColumn`.
- Verified: targeted output-column reorder test passed, release build passed, packaging passed,
  and the bundled default template is present. A fresh artifact launches at Add Files empty state.
- Pending: user-led real-app verification of Columns & Mapping loaded state, including preset/source
  popup visuals, outside dismissal, and handle drag reorder; no visual approval inferred.

### S9-T04 Phase 5 Columns & Mapping Final Interaction Correction

- Requested: Head of Design required the source dropdown bottom edge to stop at the midpoint between
  the Add New Column action seam bottom and the app-shell bottom; handle drag still did not reorder.
- Root cause: the previous menu calculation fell back to the app bottom when the action-seam anchor
  was unavailable, so the menu could still touch the shell edge. Reorder was competing with the
  enclosing vertical `ScrollView`; the handle gesture therefore lost before it could update the
  output-column order.
- Corrected: the action seam now publishes an anchor and source-menu max height ends at the exact
  midpoint between that anchor and the native app-body bottom. The handle now uses a zero-distance
  `highPriorityGesture`, so press-and-drag takes precedence over scrolling while preserving the
  existing row-stride reorder owner.
- Verified: targeted output-column reorder test passed, release build passed, packaging passed,
  and the bundled default template is present. The stale process was closed and the latest release
  artifact was launched cleanly at Add Files empty state.
- Pending: user-led loaded Columns & Mapping verification of the midpoint menu endpoint and actual
  handle drag; no visual or interaction approval inferred from engineering evidence.

### S9-T04 Phase 5 Named Preset Save Flow

- Reported: `Save Preset` had no follow-up interaction and did not add a selectable preset.
- Corrected: pressing Save Preset now opens a focused naming modal; confirmation stores the current
  output-column structure and source mappings under the entered name.
- Corrected: the new named preset is appended to the custom selector and selected immediately;
  loading any named preset restores both its columns and mappings.
- Preserved: `Standard Shot Log` remains the built-in default option, and duplicate names replace
  the existing saved definition rather than creating duplicate options.
- Verified: `swift test` passed `66/66`; release packaging is the next artifact step.
- Pending: user-led real-app verification of the naming modal, confirmation, selector addition, and
  immediate selection; no visual or interaction approval inferred from engineering evidence.

### S9-T04 Phase 5 Preset Update and Delete Flow

- Confirmed: Head of Design approved the distinction between `Save as New`, `Update`, and `Delete`
  for preset management.
- Implemented: `Standard Shot Log` is a protected built-in; custom presets receive stable IDs and
  can be updated without changing identity.
- Implemented: saving a new custom name rejects duplicates first and requires an explicit replace
  confirmation before overwriting an existing custom preset.
- Implemented: custom presets can be deleted from the dropdown after confirmation; deleting the
  selected preset returns the workflow to Standard Shot Log.
- Verified: `swift test` passed `69/69`; `Packaging/build-app.sh` rebuilt the release artifact and
  the fresh app opened at Add Files blank state.
- Pending: user-led real-app verification of Update, Save as New conflict handling, and Delete;
  no visual or interaction approval inferred from engineering evidence.

### S9-T04 Phase 5 Preset Modal Button Hierarchy Correction

- Requested: Head of Design reported that `UPDATE` and `SAVE AS NEW` read as floating text instead
  of two distinct controls inside the preset modal.
- Corrected: `UPDATE` now uses the primary charcoal raised hardware treatment, while `SAVE AS NEW`
  uses a secondary silver outlined/recessed treatment; modal geometry and actions remain unchanged.
- Verified: `swift test` passed `69/69`; release packaging succeeded and the fresh artifact opened at
  Add Files blank state.
- Pending: user-led visual confirmation of the two modal button treatments.

### S9-T04 Phase 5 Columns & Mapping Artifact Investigation

- Reported: Head of Design still saw the source menu touching the app bottom and could activate a
  row handle without moving the row, asking whether the release artifact was the cause.
- Finding: release status was not the cause. The current `dist/MetaNotesApp.app` was opened and a
  real handle drag moved the first visible row down to the fifth position. The earlier failed drag
  evidence came from a stale process/state before the latest release restart.
- Root cause of the remaining menu edge: the action-seam preference anchor was not available at
  runtime, so the midpoint calculation fell back to the app bottom.
- Corrected: the source menu now falls back to the mapping surface bottom—the actual Add New Column
  seam envelope—before calculating the midpoint with the app-shell bottom.
- Verified: targeted reorder test passed, release build and packaging passed, and the latest
  release artifact was relaunched cleanly at Add Files empty state.
- Pending: Head of Design must re-enter Columns & Mapping and verify the final menu endpoint in the
  freshly opened artifact; no approval inferred.

### S9-T04 Phase 5 Shell Corner and Type Scale Correction

- Requested: Head of Design asked to increase the `Drop source sheets` text to the lock's
  proportion and remove the square layer showing behind the rounded app shell corners.
- Root cause: the title remained at an unscaled native `14px`, while the shell radius was applied
  only to SwiftUI content; the native window background could still render as a square layer.
- Implemented: title size now derives from the locked `14px` base at native `130%` (`18.2px`),
  preserving the lock's Avenir Next fallback and tracking.
- Implemented: app content and native window both use the scaled lock radius (`13px`), with a
  transparent native window background and content-layer clipping to remove the outer square.
- Pending: rebuild and Head of Design visual recheck; S9-T04 remains open.

### S9-T04 Phase 5 Add Files Font Audit and Indicator Correction

- Requested: Head of Design asked to recheck every font on the Add Files page and make the two
  Next indicator lights visually equal.
- Finding: mono labels and filenames already matched the lock family; the remaining sans glyphs
  were still using SwiftUI's default system face, and native `3 × 1.3` sizing produced a
  subpixel `3.9px` circle that could render unevenly.
- Implemented: menu cue, plus, remove, validation marks, and Next arrow now use the lock's
  available `Avenir Next` sans fallback; mono text remains mono.
- Implemented: both Next indicator lights use one shared rounded native size (`4 × 4px`),
  preserving the lock's `3 × 3px` base measurement.
- Pending: rebuild and Head of Design visual recheck; S9-T04 remains open.

### S9-T04 Phase 5 Filename Weight and Next Arrow Correction

- Requested: Head of Design identified that dropped-file names looked heavier than the lock and
  asked for the Next arrow to use the exact lock treatment.
- Root cause: filenames used SwiftUI's implicit monospaced design rather than an explicit regular
  lock fallback; the arrow used the correct glyph but remained at an unscaled native size.
- Implemented: filenames now use regular `Menlo` at the lock's `6px` base size scaled by `1.3`.
- Implemented: Next uses the lock's `→` glyph in bold Avenir Next at the native-scaled `11px`
  size, centered in the existing hardware control. No behavior changed.
- Pending: rebuild and Head of Design visual recheck; S9-T04 remains open.

### S9-T04 Phase 5 Filename and Arrow Weight Refinement

- Feedback: Head of Design still observed the filename and arrow as heavier than the lock.
- Root cause: the row filename inherited full-white foreground contrast, and the arrow remained
  bold with full ink contrast even after the family/scale correction.
- Implemented: filename uses light Menlo rendering with the lock's `0.78` row opacity.
- Implemented: Next keeps the lock `→` glyph and Avenir Next family but uses regular weight and
  reduced ink opacity for a thinner visual result. Geometry and behavior are unchanged.
- Pending: rebuild and Head of Design visual recheck; S9-T04 remains open.

### S9-T04 P1 Add Files First Pass

- Implemented: Updated `ContentView.swift` to use the exact locked app height `420.192`, derive the native title-bar height from the locked `11%` bar, and derive title-bar horizontal padding from the locked `4%` inset.
- Implemented: Restored the locked Next panel dot-pattern origin at `8%` from the panel edge and scaled the locked `4px` spacing and `1.25px` radius for the approved native `130%` shell.
- Implemented: Added analog vertical seam treatment, rounded pattern clipping, file-panel outer depth, and the locked two-tone panel edge treatment without changing workflow behavior.
- Verified: `swift test` passed `60/60` with `0` failures.
- Verified: `MetaNotesApp/dist/MetaNotesApp.app` rebuilt successfully and the fresh Add Files empty state was inspected on macOS.
- Implemented: Applied native-scale styling from the bible to Add Files fixed details: drop-zone spacing, panel corner radii, Next control inset, file-row spacing, and status-indicator sizes; workflow behavior remains unchanged.
- Verified: The rebuilt release artifact shows the Add Files empty state with the bible-driven native-scale treatment.
- Pending: Head of Design visual review of this P1 Add Files implementation before continuing to additional visual corrections or other surfaces.
- Confirmed: Head of Design accepted the Add Files blueprint measurement correction; live DOM bounds are now the permanent overlay rule while locked target geometry remains unchanged.

### S9-T04 Phase 5 Columns & Mapping Visual Approval

- Confirmed: Head of Design approved Columns & Mapping after the row material, reorder feedback,
  dropdown endpoint, and fresh release artifact corrections.
- Locked: the fixed seven-row viewport, custom floating dropdowns, reorderable mini-panel rows,
  raised Continue control, and analog row material remain unchanged.
- Next surface: Q & Auto-fill, based on `stage2f-q-autofill-v0-4.html` and Blueprint 4.
- Scope boundary: user-led visual QA continues one interface at a time; no Generate & Verify or
  Save / Export work starts in this transition.

## Stable Constraints for the Next Roadmap

- Source metadata ต้องคง raw 100%; ห้าม edit, fill, normalize, convert หรือคำนวณค่าจาก source
- Q เป็น optional field และ camera auto-fill ต้องทำตาม lock เดิม
- Mapping ใช้ exact header match ก่อนเสมอ; semantic suggestion ใช้ได้เฉพาะรายการที่ล็อกไว้และต้องยังแก้เองได้
- Duplicate ที่ compared value ต่างกันแม้หนึ่งค่าเป็น blocking error; exact match 100% ใช้ row เดียว
- Workflow หลักมี 6 ส่วน และไม่แสดง step navigation ให้ user เห็น
- Numbers v13.0 runtime ยังเป็น deferred scope; Fixed Analog exploration ยัง discard
- Final HTML anchors ของ Stage 2C–2H ยังเป็น source of truth และห้ามสร้าง visual direction ใหม่โดยไม่มี approval
- App-only interface blueprint ต้องใช้ `app-window` เป็นกรอบอ้างอิง 100% และต้องเสร็จครบทั้งหก interfaces ก่อนกลับไปแก้ Swift geometry
- ก่อน release 1.0 ต้องตรวจ `.app` จริงบน macOS แล้วให้ Head of Design ทดสอบระบบด้วยตัวเอง; สองขั้นตอนนี้เป็น release gates และไม่ใช่การสร้าง visual direction ใหม่

### S9-T04 Phase 5 Q & Auto-fill Visual Approval

- [x] Q & Auto-fill — approved by Head of Design after the shared analog silver material, full-height vertical groove, and contained full-width header divider corrections.
- [x] Verified: focused Q behavior tests passed `2/2`, release artifact rebuilt, and the fresh `.app` launched at the Add Files entry state for user-led review.
- [x] Locked: Q remains optional with default `00`; Camera Name and Camera Angle keep the locked green auto-fill presentation.
- [x] Locked: the next interface is Generate & Verify; no workflow surface may be skipped.

### S9-T04 Phase 5 Generate & Verify Visual Approval

- [x] Head of Design approved Generate & Verify after the connected analog divider corrections.
- [x] The Verification header no longer shows a global `READY`; row statuses remain visible.
- [x] The separate result-message panel is removed.
- [x] Next interface: Save & Export.

Current interface: Save & Export — implementation begins from Stage 2H lock and Blueprint 6.

### S9-T04 Phase 5 Save & Export Visual Approval

- [x] Head of Design approved Save & Export after the shared groove alignment and native font-weight correction.
- [x] The `Shot Log Q05` output badge uses the lighter semibold treatment in both Generate & Verify and Save & Export.
- [x] Release artifact rebuilt and focused workflow tests passed.

S9-T04 visual approval was completed by Head of Design on 2026-12-12. The next step is S9-T05 full user system testing.

### S9-T04 Overall Runtime & Shell Correction

- [x] Native app shell now uses one visible MetaNotes menu bar; the extra AppKit title-bar surface is removed.
- [x] Save & Export uses CSV only and selects CSV by default.
- [x] CSV template inspection, source-drop processing, and save use Swift-native processing without launching Numbers or `osascript`.
- [x] Reset is available on every interface except Add Files, centered in the lower action bar with a distinct circular control, and returns to blank Add Files.
- [x] Full Swift test suite passed `66/66`; release packaging passed; bundled template resource is readable.
- [x] Fresh release artifact opened in Add Files blank state with one visible MetaNotes menu bar.
- [x] Final shell correction removed the native titlebar frame itself rather than only making it transparent.
- [x] Numbers document-window scripting and all remaining Numbers runtime integration were removed from the current release path.
- [x] Head of Design approved all six workflow interfaces: Add Files, Review Files, Columns & Mapping, Q & Auto-fill, Generate & Verify, and Save / Export.
- [x] S9-T04 visual QA is complete; S9-T05 is the next step and remains user-led.

Real-app workflow operation and system testing remain user-led in S9-T05.

### S9-T05 CSV-Native Runtime Migration

Status: Engineering implementation complete; user-led system test pending

- [x] Add `Brief/Shot Log Template/Shot Log Template.csv` as the bundled authoritative runtime template.
- [x] Read and validate title row, exact headers, 32-column structure, and `VFX` directly with Swift.
- [x] Generate CSV directly from verified rows and preserve raw values and locked title row.
- [x] Remove Numbers, `osascript`, and Numbers Automation permission dependencies from the runtime target.
- [x] Keep source/template collision protection and CSV round-trip validation.
- [x] Update reset and default export behavior to CSV-only.
- [x] Default Columns & Mapping applies exact header matches first; approved semantic suggestions are limited to Clip Name, White Balance, Native Resolution, Camera Tilt, Camera Roll, and Native ISO.
- [x] Ambiguous semantic candidates remain blank, and all suggestions remain editable through the source dropdown.
- [x] Removed hidden mapping restoration from preferences so a new session cannot inherit a non-exact mapping.
- [x] Swift tests passed `61/61` after CSV-native mapping updates, including semantic suggestions, ambiguity handling, and manual override preservation.
- [x] Standard Shot Log is the only preset option and uses the approved exact-first mapping defaults.
- [x] Save Preset persists output column count, names, order, required/kind state, and source metadata mappings locally.
- [x] Load Preset restores the saved column structure and mappings together; unavailable source headers remain blank.
- [x] Add New Column remains directly renameable and its renamed state is included in saved presets.
- [x] Swift tests passed `63/63`, including preset persistence and added-column rename coverage.
- [x] Add New Column now opens a floating rename field and creates the column only after Confirm; Cancel leaves the mapping list unchanged.
- [x] Swift tests passed `64/64` after the confirmed Add New Column interaction correction.
- [x] Columns & Mapping Next remains available after confirming a non-empty added column, even while its source mapping is blank; Generate & Verify still requires complete mappings.
- [x] Swift tests passed `65/65` after the Continue-gate correction; release artifact rebuilt successfully.
- [ ] Run the user-led S9-T05 real-app workflow test with production A/B/I fixtures.

### S9-T05 User-Requested Shell and Save Corrections

- [x] Destination now opens a native Save File panel with the current CSV filename prefilled; the selected file path is used by the CSV exporter.
- [x] Removed the shared title-bar three-dot decoration from every interface.
- [x] Enabled AppKit window movement explicitly (`isMovable` and `isMovableByWindowBackground`) while keeping Columns & Mapping row reorder owned by its content gesture.
- [x] Swift tests passed `70/70`; release artifact rebuilt successfully.
- [ ] Head of Design to verify the Save File interaction, clean title bar, and desktop dragging with a real pointer on the fresh artifact; CUA drag did not provide reliable window-movement evidence.

### S9-T05 Save Destination Action Consolidation

- [x] Moved the Save File dialog action to the lower action bar and kept its label as `DESTINATION`.
- [x] Removed the duplicate `DESTINATION` control from the Save Formats panel.
- [x] Confirmed dialog cancellation is a no-op; confirming a path saves immediately.
- [x] Kept the action enabled after a successful save so the user can export again to another destination.
- [x] Swift tests passed `71/71`; release artifact rebuilt successfully.
- [ ] User-led verification of the Save File interaction remains pending; no save/export was performed by the assistant.

### S9-T05 Save Destination Button Geometry

- [x] Matched the action-bar `DESTINATION` button to the Generate & Verify `Continue` button using the same `NextHardwareButton` size and material.
- [x] Changed only the button label and action; no other Save / Export geometry was changed.

### S9-T05 User-Led System Test Approval

- [x] Head of Design confirmed the current workflow corrections and approved proceeding to the next roadmap stage on 2026-12-14.
- [x] S9-T05 is closed for the current release scope; no additional workflow correction is requested before S9-T06.

### S9-T06 App Icon Preflight

Status: Complete — approved icon packaged and user-confirmed

- [x] Confirmed the packaging owner is `MetaNotesApp/Packaging/build-app.sh` with metadata in `MetaNotesApp/Packaging/Info.plist`.
- [x] Head of Design confirmed Option 2 as the approved app-icon direction on 2026-12-14.
- [x] Added the approved source image at `MetaNotesApp/Packaging/Resources/MetaNotesApp-icon-source-transparent.png` with the white canvas removed and transparency preserved outside the icon silhouette.
- [x] Regenerated `MetaNotesApp/Packaging/Resources/MetaNotesApp.icns` from the transparent source without changing the approved artwork.
- [x] Added `CFBundleIconFile = MetaNotesApp.icns` and updated `Packaging/build-app.sh` to validate and copy the icon.
- [x] `swift test` passed `71/71`; release build and fresh bundle inspection passed.
- [x] User-inspected the fresh `.app` in Finder/Launchpad where supported and confirmed the icon without the white background.

### S9-T07 Final Release Checkpoint

Status: Complete for Internal Use / Open Source
Closed: 2026-12-14

- [x] S9-T01 through S9-T06 are complete with their required user approvals and engineering evidence.
- [x] Current artifact is `MetaNotesApp/dist/MetaNotesApp.app`, version `1.0.0` / build `1`, arm64.
- [x] Current runtime is CSV-native and exports CSV only; no Numbers or `osascript` runtime dependency remains in the current release path.
- [x] Approved Option 2 app icon is present as `Contents/Resources/MetaNotesApp.icns` and declared by `CFBundleIconFile`.
- [x] Swift regression suite passed `71/71`; release packaging and fresh artifact launch passed.
- [x] No workflow, UI geometry, or runtime behavior change was introduced by S9-T06.
- [x] Release status is ready for trusted Internal Use / Open Source scope.
- [x] Developer ID signing, notarization, and Gatekeeper approval remain deferred external-distribution work and are not claimed.

Release decision: MetaNotes is ready as an Internal Use / Open Source release candidate. External binary distribution remains blocked until the documented signing and notarization workflow is completed.

## Stage 10: Internal Team Distribution Packaging

Status: Active — package implementation complete; team install verification pending
Started: 2026-12-14

Goal: สร้าง package ที่ส่งให้ทีม trusted 2–3 คนติดตั้งบน Apple Silicon Mac ได้ โดยไม่ใช้ Developer ID certificate, private key หรือ notarization

- [x] ยืนยัน scope เป็น internal team distribution เท่านั้น; external distribution และ public binary release ไม่อยู่ใน scope
- [x] กำหนด artifact เป็น ad-hoc signed `.app` ใน `.zip` พร้อม SHA-256 checksum
- [x] เพิ่ม `MetaNotesApp/Packaging/internal-release.sh` เป็นจุดสร้าง package แบบทำซ้ำได้
- [x] เพิ่ม `MetaNotesApp/PACKAGING_INTERNAL_WORKFLOW.md` สำหรับ build, install, first launch และ Gatekeeper limitation
- [x] ล้าง Finder/quarantine metadata จาก generated bundle ก่อน ad-hoc signing
- [x] ตรวจ Apple Silicon `arm64`, bundle metadata และ app icon ใน fresh artifact
- [x] `swift test` ผ่าน `71/71`
- [x] สร้าง `MetaNotesApp/dist/MetaNotesApp-internal-arm64-v1.0.0.zip`
- [x] สร้าง checksum `MetaNotesApp/dist/MetaNotesApp-internal-arm64-v1.0.0.zip.sha256`
- [x] ตรวจ checksum, แตก archive, verify ad-hoc signature และ launch จาก archive ที่แตกแล้ว
- [ ] ให้ทีม 2–3 คนติดตั้งและยืนยัน first launch บนเครื่องจริง

Acceptance check: ทีม trusted ดาวน์โหลด zip, ตรวจ checksum, ติดตั้งและเปิดแอปได้บน Apple Silicon Mac; workflow และ CSV output ไม่เปลี่ยน; เอกสารระบุชัดว่าเป็น ad-hoc internal package และไม่ใช่ notarized external distribution

Priority: Must

Known limitation: Intel Mac และ Universal binary ยังอยู่นอก scope; Developer ID signing/notarization เป็น optional future path เท่านั้น

## Stage 11: GitHub Repository Preparation

Status: Complete — public repository published and verified
Started: 2026-12-15

Goal: เตรียม source repository ให้ push ขึ้น GitHub ได้โดยไม่เผยแพร่ production data, private references, generated artifacts หรือ credential

- [x] ตรวจ workspace ก่อนเริ่มและยืนยันว่าไม่มี `.git` repository หรือ remote ปัจจุบัน
- [x] initialize local Git repository บน branch `main` โดยยังไม่สร้าง remote, commit หรือ push
- [x] ตรวจ candidate production/generated/private content ที่ไม่ควร push
- [x] เพิ่ม root `.gitignore` สำหรับ Swift outputs, generated artifacts, production data, design references และ local credentials
- [x] ยืนยัน license policy เป็น `All rights reserved` ตามแนวทางของ ShotFlow
- [x] เพิ่ม `LICENSE` ที่ระบุ copyright owner และห้ามเผยแพร่โดยไม่ได้รับอนุญาต
- [x] ยืนยันชื่อ GitHub repository เป็น `Metanotes`
- [x] ยืนยัน visibility เป็น `public`
- [x] ยืนยัน ownership policy เป็น `All rights reserved`
- [x] สร้าง README ที่ตรงกับ current CSV-native runtime และ internal distribution scope
- [x] แยก production-dependent tests ออกจาก clean-clone test suite โดยใช้ deterministic sanitized fixtures
- [x] เพิ่ม GitHub Actions สำหรับ `swift test` และ syntax validation ของ packaging scripts
- [x] ตรวจ staged file list และ secret scan ก่อน initial commit; ไม่พบ production/private/credential content
- [x] สร้าง initial commit และ publish ไปยัง public remote `LowFrequence/Metanotes` บน branch `main`

Acceptance check: clean repository ไม่มี production data หรือ credential, clone แล้ว test/build ได้ตามเอกสาร, README/license ถูกต้อง และ push ไปยัง repository ที่ผู้ใช้ยืนยันเท่านั้น
Acceptance evidence: `swift test` ผ่าน 71/71, GitHub Actions workflow ถูกเพิ่ม, remote `main` อยู่ที่ commit `15d315d48864bd301ea7a6dc5af85c36f5bd83f2`, และ README/LICENSE/icon ถูกตรวจผ่าน GitHub API

Priority: Must

Blocker: ไม่มี blocker สำหรับ Stage 11

## Stage 12: Website & v1.0 Release Metadata

Status: Complete — website approved, v1.0 metadata published, and icon rendering reverified
Started: 2026-12-15

Goal: สร้าง public product website ของ MetaNotes โดยอิงโครงสร้างเว็บไซต์ ShotFlow และยกระดับ release metadata เป็น v1.0 โดยไม่เปิดเผย internal binary package

- [x] ยืนยัน architecture เป็น static GitHub Pages website ใน docs/ โดยไม่เพิ่ม frontend framework หรือ runtime dependency
- [x] ยืนยัน website structure: header, hero, release card, workflow pipeline, feature cards, release strip และ footer
- [x] ยืนยัน design language: charcoal surfaces, silver-gray hardware, orange active state, muted green verification state และ technical typography
- [x] ยืนยัน public boundary: website/source เปิดเผยได้ แต่ signed app package ยังคง internal-only
- [x] เพิ่ม docs/index.html และ reuse approved transparent app icon ใน docs/assets/metanotes-icon.png
- [x] เพิ่ม GitHub Pages deployment workflow ที่ .github/workflows/pages.yml
- [x] เปลี่ยน app metadata เป็น version 1.0.0 / build 1 และลบ Apple Events permission description ที่ไม่ตรงกับ CSV-native runtime
- [x] สร้าง fresh internal arm64 package และตรวจชื่อ artifact เป็น v1.0.0
- [x] ตรวจ HTML/CSS, responsive layout, asset paths และ GitHub Pages deployment workflow
- [x] Head of Design ตรวจ website visual direction และยืนยัน release page
- [x] publish Stage 12 commit และ update public repository
- [x] แก้ published icon asset ที่ถูกตัดเหลือเฉพาะส่วนบน และเพิ่ม cache-busting version ให้ image URLs

Acceptance check: website เปิดได้จาก GitHub Pages, แสดง MetaNotes v1.0 อย่างถูกต้อง, ไม่มี public binary download claim, icon โหลดได้, app metadata/package เป็น 1.0.0, Swift tests และ internal release build ผ่าน

Priority: Must

Acceptance evidence: swift test ผ่าน 71/71, fresh internal package เป็น MetaNotesApp-internal-arm64-v1.0.0.zip, desktop/mobile preview ผ่าน, Head of Design ยืนยัน website แล้ว, และ live GitHub Pages refresh หลังแก้ไขแสดง icon เต็มทั้ง header กับ release card

Known limitation: GitHub Pages ต้องเปิดใช้ใน repository settings หาก workflow ยังไม่ได้รับสิทธิ์ deploy โดยอัตโนมัติ

Incident note: GitHub Pages เคยเสิร์ฟ `docs/assets/metanotes-icon.png` ที่มีภาพเพียงส่วนบน แม้ asset ใน workspace ถูกต้อง จึงแก้ด้วยการ publish blob ที่ถูกต้องและใช้ `?v=1` เพื่อหลีกเลี่ยง cache เดิม; ไม่ได้เปลี่ยน design หรือ app behavior
