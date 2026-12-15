# MetaNotes — Final Lock HTML Interfaces

เอกสารรวม source of truth ของ HTML final lock สำหรับ primary workflow ของ MetaNotes

- อัปเดต: 2026-12-09
- ขอบเขต: Stage 2C–2H final HTML anchors
- ผู้รับผิดชอบการ approve visual: Head of Design
- สถานะ: ใช้เป็น reference สำหรับ Visual QA และ native macOS implementation

## หลักการใช้เอกสารนี้

ไฟล์ HTML ที่ระบุด้านล่างเป็น visual และ interaction anchor ของแต่ละ interface ห้ามสร้าง visual direction ใหม่หรือเปลี่ยน locked behavior โดยอ้างจาก exploration รุ่นเก่า

เอกสารนี้สรุปสิ่งที่ต้องคงไว้ ส่วน source จริงยังอยู่ในไฟล์ HTML แต่ละไฟล์

## Workflow map

| ลำดับ | Interface | Final lock HTML | สถานะหลัก |
| --- | --- | --- | --- |
| 1 | Add Files | [stage2c-option3-monitor-split-v0-13.html](stage2c-option3-monitor-split-v0-13.html) | Empty / files added |
| 2 | Review Files | [stage2d-add-files-inline-validation-v1-9.html](stage2d-add-files-inline-validation-v1-9.html) | Inline validation |
| 3 | Columns & Mapping | [stage2e-columns-mapping-v1-5.html](stage2e-columns-mapping-v1-5.html) | Loaded template |
| 4 | Q & Auto-fill | [stage2f-q-autofill-v0-4.html](stage2f-q-autofill-v0-4.html) | Optional Q / auto-fill |
| 5 | Generate & Verify | [stage2g-generate-verify-v0-11.html](stage2g-generate-verify-v0-11.html) | Ready / verified |
| 6 | Save / Export | [stage2h-save-export-v0-3.html](stage2h-save-export-v0-3.html) | Ready / saved |

หมายเหตุ: Review Files เป็น inline component ภายใน Add Files ไม่ใช่ visible workflow page แยกใน normal flow

## Shared visual system

ทุก interface ต้องสืบต่อ visual language เดียวกัน:

- compact floating app บน desktop ที่มี dark chrome และ traffic lights
- cool silver-gray hardware surface เป็นพื้นหลัก
- charcoal หรือ black เฉพาะพื้นที่ที่ต้องการ focus และ contrast
- orange ใช้เป็น functional accent และ interaction cue อย่างจำกัด
- green ใช้กับ pass, ready หรือ success state
- coral / red ใช้กับ blocking error และ validation problem เท่านั้น
- rounded rectangles, recessed seams, modular panels และ subtle inner shadows
- readable sans สำหรับ interface text และ compact technical typography สำหรับ metadata
- generous whitespace และ hierarchy ที่อ่านได้เร็ว
- circular motifs และ dot patterns ใช้เฉพาะเมื่อช่วย interaction หรือ system feedback
- ไม่มี visible step navigation ใน primary workflow

ข้อจำกัดร่วม:

- source metadata ต้องคง raw 100% ห้ามแก้ เติม normalize หรือแปลงค่า source-derived
- workflow หลักมี 6 ส่วนตามตารางด้านบน
- Q เป็น optional
- Mapping ใช้ exact header match ก่อนเท่านั้น
- duplicate ที่ compared value ต่างกันแม้หนึ่งค่าเป็น blocking error
- exact duplicate ที่ตรงกัน 100% ใช้ row เดียวใน output
- ห้ามกด Save / Export หรือเขียนไฟล์ระหว่าง visual review โดยอัตโนมัติ

## 1. Add Files

### Source of truth

- ไฟล์: [stage2c-option3-monitor-split-v0-13.html](stage2c-option3-monitor-split-v0-13.html)
- Stage: 2C
- Anchor: Option 3 Monitor Split v0.13

### โครงสร้างที่ล็อก

- App shell เป็นหน้าต่างขนาด compact ลอยอยู่บน desktop
- window bar มี traffic lights, ชื่อ `MetaNotes` และ menu cue
- พื้นที่หลักแบ่งเป็นสอง panel
  - ซ้าย: silver-gray Drop zone
  - ขวา: black file monitor
- Drop zone แสดง `Drop source sheets` และ `CSV / NUMBERS`
- File monitor แสดงรายชื่อ source files ที่ถูกเพิ่ม
- control panel ด้านล่างฝั่ง monitor มี speaker dot pattern และปุ่ม Next สี silver-gray
- files-added state มี indicator lights สีส้ม 2 จุดเหนือปุ่ม Next
- ขนาด indicator lights เท่ากับ speaker grille dots และไม่รบกวนการจัดแนวปุ่ม

### States

- Empty: ยังไม่มี source sheets และ Next ใช้งานไม่ได้
- Files added: มีรายชื่อไฟล์, indicator พร้อม และ Next ใช้งานได้

### Behavior ที่ต้องคงไว้

- รองรับการเพิ่ม source sheet จาก drop/import boundary
- ห้ามแสดง step navigation
- Next ต้องพาไปสู่ review behavior ที่เป็น inline validation ตาม interface ถัดไป
- app width, outer surface width และ app height ต้องคง sizing baseline เดิม เว้นแต่มีการ re-lock อย่างชัดเจน

## 2. Review Files

### Source of truth

- ไฟล์: [stage2d-add-files-inline-validation-v1-9.html](stage2d-add-files-inline-validation-v1-9.html)
- Stage: 2D
- Anchor: inline file review v1.9
- Base row treatment: v0.7
- Error issue presentation: v1.2

### โครงสร้างที่ล็อก

- review อยู่ใน file monitor ของ Add Files แบบ inline
- ทุก file row มี filename และ trailing status icon
- status ที่รองรับคือ pass, checking และ blocking error
- remove `×` มีในทุก row ไม่ว่า row จะ pass, checking หรือ error
- remove `×` ซ่อนเป็นค่าเริ่มต้นและปรากฏเมื่อ hover row
- remove `×` อยู่ถัดจาก filename และก่อน status icon
- selected row ใช้จุดสีส้มขนาด 3px เท่านั้น
- selected-only indicator จะปรากฏหลัง user เลือก row ไม่ใช่เพียง hover หรือ focus

### Duplicate rules

- ตรวจ duplicate ทันทีที่ file ถูกเพิ่ม
- ถ้า duplicate rows ต่างกันแม้เพียงหนึ่ง compared column ให้ถือเป็น blocking error
- ทุกไฟล์ที่เกี่ยวข้องกับ duplicate ต้องมี error icon
- ไฟล์ที่ไม่เกี่ยวข้องต้องคงสถานะ pass
- exact duplicate ที่ตรงกัน 100% รวม blank values และ raw values ผ่านได้
- เมื่อ exact duplicate ผ่าน ระบบใช้เพียง row เดียวใน output
- issue list ต้อง scope ตาม source file และ header sheet ที่ user เลือก
- duplicate ข้ามไฟล์อาจแสดงใน review ของทั้งสองไฟล์ แต่ validation engine นับเป็น issue เดียว

### Blocking behavior

- หากมี blocking issue ใด ๆ Continue / Next ต้อง disabled
- การเลือก affected row ต้องเปิดเหตุผลที่เฉพาะเจาะจง
- error state ที่มีหลาย issue ใช้ dedicated scrollable issue list
- เมื่อ issue list ล้น ให้เฉพาะ issue list scroll ได้; source rows และ Next ต้องยังอยู่ในมุมมอง
- ห้ามใช้ separate-page Review Files เป็น normal workflow model

## 3. Columns & Mapping

### Source of truth

- ไฟล์: [stage2e-columns-mapping-v1-5.html](stage2e-columns-mapping-v1-5.html)
- Stage: 2E
- Anchor: loaded template, seven visible rows, v1.5

### โครงสร้างที่ล็อก

- เป็น column-management surface ไม่ใช่ dense spreadsheet
- column list เป็น primary object และต้อง scan ได้ง่าย
- column name แก้ไข inline ในแต่ละ row
- drag handle แสดงตลอดเวลาเพื่อ reorder
- remove column ทำทันทีเมื่อกด ไม่ต้องมี confirmation step
- มี source mapping select ต่อ output column
- มี `Add New Column`
- Preset control อยู่มุมขวาบนของ panel
- Preset ใช้ compact selector และ `Save as Preset`
- มี Continue action ที่ action bar

### Mapping rules

- native implementation ต้อง populate `Source metadata` จาก header จริงของ imported source sheets
- ห้ามใช้ placeholder output-column list จาก HTML เป็นข้อมูลจริง
- auto-mapping ต้องลอง exact match ระหว่าง output column identity กับ source header ก่อน
- ถ้าไม่พบ exact match ให้ mapping เป็น blank เพื่อให้ user เลือกเอง
- mapping เป็นเพียง output-column-to-source-header pairing
- mapping ห้ามแก้ เติม normalize rename หรือเปลี่ยน source metadata values

## 4. Q & Auto-fill

### Source of truth

- ไฟล์: [stage2f-q-autofill-v0-4.html](stage2f-q-autofill-v0-4.html)
- Stage: 2F
- Anchor: Alternate A, v0.4

### โครงสร้างที่ล็อก

- ใช้ visual language เดิมจาก Add Files และ Columns & Mapping
- Q input เป็น black field
- ค่าเริ่มต้นของ Q คือ `00`
- Q เป็น optional
- Camera Name และ Camera Angle เป็น read-only auto-fill preview
- auto-fill values ใช้สีเขียว
- มี green indicator ก่อน `Camera Name` และ `Camera Angle`
- มี quiet dot / grille pattern ในพื้นที่ว่างใต้ Q field
- มี Back และ Continue actions

### Behavior ที่ต้องคงไว้

- user กรอก Q ได้ใน session เดียว
- Q ที่กรอกจะถูกใช้กับ output rows ตามกติกาเดิม
- การ auto-fill ต้องไม่แก้หรือเติม source-derived metadata แบบเงียบ ๆ
- Alternate B ไม่ใช่ final direction และห้ามนำมาแทนที่โดยไม่มี lock ใหม่

## 5. Generate & Verify

### Source of truth

- ไฟล์: [stage2g-generate-verify-v0-11.html](stage2g-generate-verify-v0-11.html)
- Stage: 2G
- Anchor: v0.11

### ข้อมูลที่ต้องแสดง

- output filename เช่น `Shot Log Q05`
- Rows summary
- Columns summary
- verification report แบบย่อ
- source values fidelity: `100%`
- row count เช่น `221 / 221`
- column count เช่น `32`
- duplicate check เช่น `Ready`
- sort order เช่น `A–Z / roll / clip`

### สิ่งที่ไม่ต้องแสดง

- full output table
- `Numbers + CSV` ในหน้านี้
- source-sheet count
- header ซ้ำซ้อนหรือ explanatory copy ที่ไม่จำเป็น

### Visual hierarchy ที่ล็อก

- output filename เป็น bold white text บน rounded solid charcoal badge
- Rows และ Columns เป็น read-only mini panels สี silver-gray
- label อยู่ด้านนอก panel
- ตัวเลขอยู่กึ่งกลางและใช้สีส้มกับ typography ที่หนักกว่า
- divider lines ต่อถึง inner edge ของ modal
- central divider ต้องเชื่อมกับ bottom action divider

### State transition

- ready state: action คือ `Generate & Verify`
- หลัง checks ผ่านทั้งหมด: action เปลี่ยนเป็น `Continue`
- verified state ใช้ green pass treatment
- ห้ามไป Save / Export ก่อน verification ผ่าน
- blocking error และ warning ที่ยังไม่อยู่ใน normal-path HTML anchor ต้องไม่ถูกเติม behavior ใหม่ระหว่าง visual review

## 6. Save / Export

### Source of truth

- ไฟล์: [stage2h-save-export-v0-3.html](stage2h-save-export-v0-3.html)
- Stage: 2H
- Anchor: normal save path, v0.3

### โครงสร้างที่ล็อก

- follows verified output จาก Generate & Verify
- Numbers และ CSV ถูกเลือกไว้เป็นค่าเริ่มต้นทั้งคู่
- user เลือก Numbers, CSV หรือทั้งสอง format ได้
- แสดงชื่อไฟล์:
  - `Shot Log Q05.numbers`
  - `Shot Log Q05.csv`
- destination ใช้ปุ่ม compact ชื่อ `Destination`
- ไม่แสดงข้อความ `Same folder as source` ใน UI
- default destination behavior คือ same folder as source
- native implementation อาจเปิด macOS folder picker จากปุ่ม `Destination`
- save action สะท้อนจำนวน format ที่เลือก
- หลัง save สำเร็จ action เปลี่ยนเป็น saved state

### State transition

- 2 formats selected: `Save 2 files`
- 1 format selected: `Save 1 file`
- ไม่มี format selected: save disabled และแสดง `Select format`
- save สำเร็จ: action เป็น `Saved`, result เป็น green success treatment
- เปลี่ยน selection หรือ destination ต้อง reset saved state กลับเป็น ready state

### ขอบเขตของ anchor

- HTML นี้เป็น final lock ของ normal save path
- warning, folder access failure, save error และ partial save เป็น failure-state design แยกต่างหาก
- ห้ามแสดง `Saved` ก่อน output ที่เลือกทั้งหมดผ่านการ save และ round-trip validation ตาม behavior contract

## Cross-interface acceptance checklist

- [ ] เปิด `.app` จริงและตรวจ shell, window size, dark chrome, title และ hierarchy
- [ ] ไม่มี visible step navigation
- [ ] Add Files มี empty และ files-added state ตาม anchor
- [ ] Review Files เป็น inline review และแสดง validation boundary ใน surface เดียวกัน
- [ ] Columns & Mapping ใช้ exact-header match ก่อน และแสดง blank เมื่อหา exact match ไม่พบ
- [ ] Q เป็น optional และ Camera Name / Camera Angle แสดง auto-fill ตาม lock
- [ ] Generate & Verify แสดง summary และ verification report โดยไม่แสดง full table
- [ ] Save / Export แสดง format choices, Destination และ save action ตาม normal path
- [ ] source metadata ยังคง raw 100%
- [ ] blocking duplicate หยุดการไปต่อ
- [ ] exact duplicate 100% ใช้ row เดียว
- [ ] ไม่กด Save / Export ระหว่าง visual review โดยอัตโนมัติ

## ห้ามใช้เป็น final reference

- Fixed Analog exploration ทั้งชุด
- button study ที่ถูก discard
- `stage2d-review-files-v0-1.html` ในฐานะ separate-page normal workflow
- Stage 2F Alternate B
- proposed failure-state artifacts ในฐานะ replacement ของ normal-path anchors
- visual direction ใหม่ที่ยังไม่มี explicit lock

## เอกสารอ้างอิง

- [STAGE9_T04_HANDOFF.md](STAGE9_T04_HANDOFF.md)
- [ROADMAP.md](ROADMAP.md)
- [.codex/locks/metanotes-lock.md](.codex/locks/metanotes-lock.md)
- [STAGE9_VISUAL_QA.md](STAGE9_VISUAL_QA.md)
