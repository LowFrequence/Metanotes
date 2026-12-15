# MetaNotes — Fixed Analog Interface Exploration

## Stage 1: Control Map v0.1

สถานะ: พร้อม review

เอกสารนี้เป็น exploration ใหม่ แยกจาก final lock เดิมทั้งหมดของ Stage 2C–2H

## เป้าหมาย

ทำให้ MetaNotes มี fixed interface เหมือน analog device โดยให้ monitor เป็นพื้นที่หลักที่เปลี่ยน state แทนการเปลี่ยนรูปทรงของ app ทั้งหน้า

## Fixed Control Inventory

### 1. Back

- ตำแหน่ง: navigation zone เดิม
- รูปแบบ: ปุ่มรองแบบ flat มีลูกศรย้อนกลับ
- ใช้ร่วมกัน: Add Files, Review, Columns & Mapping, Q, Generate & Verify และ Save / Export
- สถานะ: enabled เมื่อย้อนกลับได้, inactive ที่ state แรก

### 2. Main Action

- ตำแหน่ง: primary action zone เดิม
- รูปแบบ: square silver-gray hardware button, icon ดำ, indicator light ด้านบน
- ตัวปุ่มไม่พิมพ์ชื่อ action ถาวร เพื่อให้ใช้ซ้ำได้ทุก state
- ชื่อ action แสดงใน monitor ตามบริบท:
  - `Next`
  - `Continue`
  - `Generate & Verify`
  - `Export`
- สถานะ: ready, disabled, processing, passed, error

### 3. Add New Column

- ตำแหน่ง: utility zone เดิม
- รูปแบบ: ปุ่มเล็กที่มี `+` สีส้ม
- active เฉพาะ Columns & Mapping
- state อื่นยังอยู่ใน chassis แต่ลด contrast และกดไม่ได้

### 4. Preset Selector

- ตำแหน่ง: preset zone เดิม
- รูปแบบ: custom selector / knob แบบเรียบ ไม่ใช้ native OS dropdown
- active เฉพาะ Columns & Mapping และ Settings
- preset ที่เปลี่ยนมีผลกับ session ถัดไปตาม rule เดิม

### 5. Save Preset

- ตำแหน่ง: อยู่คู่กับ Preset Selector
- รูปแบบ: ปุ่มวงกลม silver-gray ขนาดเล็ก มี icon สีส้ม
- active เฉพาะ Columns & Mapping และ Settings
- เปิด modal ตั้งชื่อ preset ตาม behavior ที่ล็อกไว้

### 6. Settings Menu

- ตำแหน่ง: menu bar ของ app
- รูปแบบ: menu control เดิมบน title bar
- ใช้เข้า universal Settings
- ไม่เปลี่ยนเป็นปุ่มใน monitor

## สิ่งที่ไม่ใช่ Fixed Button

สิ่งเหล่านี้อยู่ภายใน monitor เพราะผูกกับข้อมูลของ state นั้นโดยตรง:

- Drop zone
- File row และ remove `×`
- Issue list และการ scroll
- Drag handle
- Inline rename
- Source metadata dropdown
- Q input
- Read-only auto-fill values

## Main Action Reuse Matrix

| Monitor state | Main Action | เงื่อนไข |
|---|---|---|
| Add Files | `Next` | ไฟล์ผ่านการตรวจเบื้องต้น |
| Review pass | `Next` | ไม่มี blocking issue |
| Review error | `Next` disabled | ยังมี blocking issue |
| Columns & Mapping | `Continue` | mapping ครบ หรือ column ที่ไม่ใช้ถูกลบ |
| Q & Auto-fill | `Continue` | Q ใช้ค่า default หรือ user กรอกค่าแล้ว |
| Generate & Verify | `Generate & Verify` | พร้อมสร้าง output |
| Verified | `Continue` | verification ผ่าน |
| Save / Export | `Export` | เปิด folder picker ก่อน export |
| Saved | `Saved` | Numbers และ CSV ถูกสร้างครบ |

## Export Rule ในแนวทางใหม่นี้

- ระบบ export Numbers และ CSV พร้อมกันเสมอ
- ไม่มีปุ่มเลือก Numbers / CSV
- ไม่มีปุ่ม Destination แยก
- เมื่อกด `Export` ระบบเปิด folder picker อัตโนมัติ
- picker เปิดที่ source folder เป็นค่าเริ่มต้น
- user ยืนยัน folder แล้วจึงเริ่ม export
- ถ้า user cancel picker ให้กลับมาที่ state พร้อม export

## State Feedback

- Orange: action ที่พร้อมใช้งาน หรือ selection ที่ต้องตัดสินใจ
- Green: pass / saved
- Red: blocking error หรือ export failure
- Silver-gray: fixed hardware และ inactive control
- Charcoal: monitor หรือ focus area

## Acceptance Gate ของ Stage 1

- [ ] ผู้ใช้เข้าใจว่าปุ่มหลักหนึ่งปุ่มเปลี่ยนหน้าที่ตาม monitor ได้
- [ ] ปุ่มที่ไม่เกี่ยวกับ state ปัจจุบันไม่รบกวนสายตา
- [ ] ไม่มีฟังก์ชันซ้ำระหว่าง fixed control กับ monitor control
- [ ] Fixed chassis ยังดู compact และไม่กลายเป็น control panel ที่แน่นเกินไป
- [ ] State เดิมทั้งหมดจาก final lock ยังรองรับได้โดยไม่เปลี่ยน data behavior

## Open Decisions ก่อนทำ HTML

- จะให้ inactive controls เห็นชัดระดับไหนใน chassis
- Main Action ควรใช้ icon เดียวตลอด หรือเปลี่ยน icon ตาม state
- ถ้า source files มาจากหลาย folder, folder ใดควรเป็นจุดเริ่มต้นของ picker
- กรณี export สำเร็จเพียงไฟล์เดียว ควรแสดง partial failure ใน monitor อย่างไร
