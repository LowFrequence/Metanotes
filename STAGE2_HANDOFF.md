# MetaNotes — Stage 2 Chat Handoff

วันที่ hand-off: 2026-11-28  
Stage: Stage 2 — UI Design in HTML  
สถานะ: Not started / reset จากจุดเริ่มต้น

## Project destination

สร้าง macOS app ชื่อ MetaNotes สำหรับช่วยจัดการ metadata จาก footage ในงาน
film editing โดยรวม metadata CSV จากหลายกล้อง เติมลงใน Shot Log template ที่
ถูกต้อง และ export เป็น Numbers หรือ CSV ที่ใช้งานกับ Shot Notes X ได้จริง

## Important ownership decision

ผู้ใช้เป็น Head of Design และเป็นคนตั้งต้น visual direction, interaction model,
layout และ design language ของ MetaNotes เอง

Stage 2 ต้องเริ่มใหม่จากศูนย์ใน chat นี้ ผู้ช่วยห้ามสร้าง visual direction,
HTML prototype, CSS system, mockup หรือ design assumption ขึ้นมาก่อนที่ผู้ใช้จะ
กำหนดทิศทางและอนุมัติให้เริ่ม

Prototype ที่ assistant เคยสร้างก่อนหน้านี้ถูก discard แล้วทั้งหมด ไม่ใช่ design
reference, ไม่ใช่ design anchor และห้ามนำกลับมาใช้หรืออ้างอิงต่อ

## Files to read first

อ่านไฟล์เหล่านี้ก่อนตอบหรือทำงานใด ๆ:

1. `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/Brief/Metanotes_Brief1.txt`
2. `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/ROADMAP.md`
3. `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/.codex/locks/metanotes-lock.md`
4. `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/Brief/Shot Log Template.numbers`
5. `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/Brief/For Shot Notes/GSK Shot Log Q05.numbers`
6. `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/Brief/For Shot Notes/GSK Shot Log Q05.csv`
7. CSV ทุกไฟล์ใน `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/Brief/OCF Metadata/`

ไฟล์ใน `spike/` เป็น compatibility evidence และ implementation note จาก Stage 1
เท่านั้น ไม่ใช่ UI reference

## Locked product and data rules

- ใช้ Shot Log template รุ่นล่าสุดที่มี column `VFX` เป็น authoritative template
- ต้องรักษา title row `Shot Notes X Shot Log v4` ใน CSV export
- CSV output เปลี่ยนเฉพาะนามสกุลจาก Numbers เป็น CSV ตาม reference
- ต้องรองรับชื่อกล้องตั้งแต่ A ถึง Z ไม่จำกัดแค่ A, B และ I
- Sorting ต้องเรียงตาม camera letter → roll number ที่อยู่ก่อน `C` → clip number ที่อยู่หลัง `C`
- ตัวอย่าง `A_0031C001`: roll = `0031`, clip = `001`
- ตัวอย่าง `I003_C001`: roll = `003`, clip = `001`
- ถ้าชื่อ clip แบบเต็มซ้ำกันข้ามไฟล์ ให้เปรียบเทียบ duplicate rows ตาม columns ที่ใช้ตรวจ: ต่างกันแม้เพียงหนึ่ง column เป็น blocking issue ต้องรายงานทันทีและห้ามไปต่อ; ถ้า exact match 100% ให้ผ่านและใช้เพียง row เดียวใน output
- metadata ทุกค่าต้องรักษาให้ตรงกับ source 100% ห้าม normalize หรือเปลี่ยนรูปแบบโดยเงียบ ๆ
- `Camera Name` และ `Camera Angle` auto-fill จากตัวอักษรแรกของชื่อ clip และใช้ uppercase
- `Q` เป็นค่าที่ผู้ใช้กรอกครั้งเดียว แล้ว auto-fill ทุก output row
- ต้องใช้ template เดิมเป็นฐาน ไม่สร้าง Numbers document จาก blank schema
- UI ต้อง design เป็น HTML ให้เสร็จและได้รับการยอมรับก่อน integrate เป็น Swift
- ผู้ใช้เป็นคน approve design stage ก่อนเริ่ม Swift implementation

## Stage 1 status

สิ่งที่ผ่านแล้ว:

- authoritative template ปัจจุบันเปิดและเติมข้อมูลผ่าน Numbers 14.5 ได้
- reference ที่มีต้นทางจาก Numbers 13.0 เปิดและ round-trip ผ่าน Numbers 14.5 ได้
- ตรวจ 221 source rows, 32 output columns, `VFX`, title row และ data round-trip match 100%
- ตรวจ sorting rule, duplicate comparison / exact-match dedupe และ camera letter A–Z แล้ว
- เพิ่ม compatibility spike ที่ preserve raw strings โดยบังคับ data range เป็น text ก่อนเขียน

สิ่งที่ยังค้างใน release gate:

- ทดสอบด้วย Numbers 13.0 runtime จริงใน environment ที่ติดตั้ง Numbers รุ่นนั้น
- ทดสอบ Numbers missing / Automation permission unavailable

Stage 1 ที่ยังค้างไม่ควรถูกใช้เป็นเหตุผลให้เริ่มเขียน Swift ก่อน design stage จะจบ

## Stage 2 goal

ออกแบบ workflow และ visual system ของ MetaNotes ใน HTML ให้ครบและชัดเจนก่อน
เริ่ม Swift integration โดยเริ่มจาก design direction ที่ผู้ใช้ตั้งต้นเอง

Stage 2 ควรครอบคลุมอย่างน้อย:

- app shell และ navigation model
- import flow สำหรับ CSV หลายไฟล์
- source/target mapping summary และการเปลี่ยน target column
- Q input และ auto-fill behavior
- sorting preview และ row-level data preview
- duplicate blocking issue state
- empty, loading, warning, success และ error states
- export choice ระหว่าง Numbers / CSV
- final validation gate ก่อน export

## Stage 2 working protocol

1. Chat ใหม่อ่าน hand-off นี้, `ROADMAP.md`, lock file และ brief/reference ให้ครบ
2. Chat ใหม่สรุปความเข้าใจและถาม/รอ design direction จากผู้ใช้
3. ห้ามสร้าง HTML, CSS, mockup หรือ screenshot ก่อนผู้ใช้อนุมัติ direction ที่จะเริ่ม
4. เมื่อผู้ใช้ให้ direction แล้ว จึงสร้าง HTML prototype แบบเป็น stage เต็ม
5. ทุกครั้งที่มี design revision ต้องระบุ version และสิ่งที่เปลี่ยน
6. ห้ามเริ่ม Swift integration จนกว่า user จะ approve HTML prototype ครบ primary flow และ edge states
7. เมื่อ design ถูก approve แล้ว ค่อยบันทึก design version anchor ใน lock file

## Acceptance gate for Stage 2

Stage 2 จะถือว่าเสร็จเมื่อ:

- ผู้ใช้ approve HTML prototype ด้วยตัวเอง
- primary workflow ครบตั้งแต่ import ถึง export
- edge states ที่เกี่ยวข้องถูกออกแบบครบ
- data-heavy table และ issue states อ่านง่ายและตรวจสอบได้
- design version มีไฟล์และ preview anchor ที่ตรวจย้อนกลับได้
- ไม่มีการเปลี่ยน behavior ที่ขัดกับ locked data rules

## What the next chat should do first

อย่าเริ่มเขียนโค้ดทันที ให้ตอบกลับด้วย:

1. สรุปความเข้าใจของ project และ Stage 2
2. ยืนยันว่า prototype เดิมถูก discard และ Stage 2 reset แล้ว
3. สรุป locked constraints ที่กระทบ UI
4. ระบุสิ่งที่ต้องการจากผู้ใช้เพื่อเริ่ม design direction
5. รอคำสั่งจากผู้ใช้ก่อนสร้าง artifact ใด ๆ
