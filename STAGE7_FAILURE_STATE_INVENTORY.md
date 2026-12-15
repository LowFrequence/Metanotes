# MetaNotes Stage 7 Failure-State Inventory

วันที่ตรวจ: 2026-12-08
สถานะ: S7-T01 complete — inventory only; ยังไม่มีการเปลี่ยน visual direction หรือ runtime behavior

## ขอบเขตและหลักฐาน

ตรวจเทียบสามชั้นของระบบ:

- Locked decisions ใน `.codex/locks/metanotes-lock.md`
- Final HTML anchors: `stage2g-generate-verify-v0-11.html` และ `stage2h-save-export-v0-3.html`
- Native Swift behavior ใน `WorkflowModel.swift`, `WorkflowStore.swift`, `ContentView.swift`, `OutputVerificationEngine.swift`, `OutputSaver.swift` และ test suite

เอกสารนี้ไม่ใช่ design proposal และไม่สร้าง behavior ใหม่ขึ้นมาแทนสิ่งที่ยังไม่ได้ approve

## กฎที่ต้องคงเดิม

- Stage 2G normal path ยังคงเป็น `Generate & Verify` → verified → `Continue`
- Stage 2H normal path ยังคงเลือก Numbers, CSV หรือทั้งสอง format และแสดง `Saved` เมื่อสำเร็จ
- Source metadata ต้อง raw 100%; error state ห้ามแก้ เติม normalize หรือคำนวณ source values
- Duplicate ที่ compared value ต่างกันแม้หนึ่งค่าเป็น blocking error; exact match 100% ใช้ row เดียว
- Workflow หลักยังมี 6 ส่วน และไม่แสดง step navigation ให้ user เห็น
- Final HTML anchors ยังคงเป็น visual source of truth; inventory นี้ไม่เลือก style หรือข้อความใหม่

## 1. Generate & Verify

| State | Locked / HTML evidence | Native Swift behavior ปัจจุบัน | ช่องว่างที่ยังเปิด |
|---|---|---|---|
| Ready ก่อน generate | v0.11 แสดง output summary, Rows, Columns, verification report และปุ่ม `Generate & Verify` | `verificationState == .notStarted`; ปุ่มเปิดเมื่อ source validation, mapping และ Q พร้อม | HTML ไม่แสดงเหตุผลแยกตามแต่ละ prerequisite เมื่อปุ่ม disabled |
| Verified | v0.11 เปลี่ยน report เป็น pass สีเขียว และปุ่มเป็น `Continue` | `verificationState == .passed`; `canContinue == true`; ไป Save / Export ได้ | ไม่มี gap ใน normal path ที่ถูก lock |
| Source blocking issue | Stage 2D lock กำหนดให้ blocking issue หยุด gate; Stage 2G lock ยังไม่มี visual error state | ปุ่ม generate disabled; แสดงข้อความ blocking issue แรกใน coral card; state ภายในยังเป็น `.notStarted` | ยังไม่มี final visual anchor ของ state นี้ใน Generate & Verify |
| Output verification failure | Swift สร้าง `outputVerificationIssues` เป็น blocking issues เช่น unmapped column, row loss, unexpected row, duplicate row หรือ column count mismatch | verification state ไม่ผ่าน; result เป็น `Verification requires attention`; ปุ่มยัง disabled | รายละเอียด output issues ไม่ถูกแสดงเป็น issue list; ผู้ใช้ยังไม่เห็น recovery path ที่ออกแบบไว้ |
| Output generation failure | `generateAndVerify()` จับ error แล้วสร้าง blocking `ValidationIssue` | แสดงสถานะ blocked จาก derived state แต่ใช้ข้อความเดียวกับ output verification failure | แยก generation failure จาก verification failure ไม่ได้ใน UI |
| Warning | Model มี `IssueSeverity.warning` | ไม่พบ producer ของ warning ใน validation/output engines และไม่มี warning state ใน view | ต้องตัดสินใจก่อนว่า warning มีจริงใน scope หรือคง blocking-only behavior |
| Re-run หลังแก้ upstream | การกลับไปแก้ Q/mapping/source reset verification state | `setQValue`, mapping และ source changes ล้าง output verification และกลับ `.notStarted` | ยังไม่มี visual rule ว่าจะสื่อว่า output เก่าถูก invalidate อย่างไร |

### สรุป Generate & Verify

Native gate ป้องกันการไปต่อได้ถูกต้อง แต่ domain state ยังมีเพียง `notStarted` กับ `passed` ส่วน blocked state ถูกอนุมานจาก issue arrays และ prerequisite flags การออกแบบ S7-T02 จึงต้องตัดสินใจเรื่องการแสดงเหตุผลและ recovery โดยไม่เปลี่ยน normal path

## 2. Save & Export

| State | Locked / HTML evidence | Native Swift behavior ปัจจุบัน | ช่องว่างที่ยังเปิด |
|---|---|---|---|
| Ready to save | v0.3 แสดง verified output, selected formats, `Destination` และ `Save` | `saveState == .ready`; save เปิดเมื่อ verified, ไม่มี blocking issue, มี format และ template | normal path สอดคล้องกัน |
| No format selected | HTML ปิดปุ่มและเปลี่ยน label เป็น `Select format` | `canSave == false`; primary action แสดง `Select format` และ disabled | ไม่มี gap สำคัญใน normal gate |
| Custom destination selected | HTML แสดงปุ่ม `Destination` แต่ไม่แสดง path | Swift เปิด native folder picker, เก็บ `.customFolder(URL)` และ reset save state | HTML ไม่กำหนด selected-folder detail หรือ cancel behavior เป็น visual state |
| Saved | v0.3 เปลี่ยน state เป็น `Saved` และแสดง selected formats | `saveState == .saved`; เก็บ `savedOutputURLs`; save action ปิด | normal success path สอดคล้องกัน |
| Destination unavailable | ยังไม่มีใน HTML final lock | `OutputSaveError.noSourceFolder` หรือ `.destinationNotFound(URL)` ถูกแสดงผ่าน `lastSaveError` สี coral; กลับ ready | ยังไม่มี failure visual anchor, recovery copy หรือ reselect affordance ที่ approve แล้ว |
| Template missing / output not verified / blocking issue | ยังไม่มีใน HTML final lock | gate ปิดปุ่ม; direct save path มี typed error แต่ user มักไม่เห็นเหตุผลจาก primary action | ต้องตัดสินใจว่าจะแสดง preflight reason หรือคง silent disabled gate |
| Existing output / protected input | ยังไม่มีใน HTML final lock | `.fileAlreadyExists(URL)` และ `.protectedInput(URL)` แสดงเป็นข้อความ error; state กลับ ready | ยังไม่มี recovery action ที่ชัดเจน เช่น เปลี่ยน destination หรือ rename output |
| Numbers write / CSV export / round-trip failure | ยังไม่มีใน HTML final lock | error ถูก normalize ผ่าน `OutputSaveError`; `lastSaveError` แสดงข้อความ; created outputs ถูก cleanup แล้ว | ยังไม่มี visual distinction ระหว่าง format เดียวกับสอง format และยังไม่กำหนด copy สำหรับ retry |
| Partial-save attempt | lock ระบุ partial save เป็น open design item | `OutputSaver` สร้าง output จาก working copy และพยายามลบ outputs ที่สร้างเมื่อเกิด error; cleanup ใช้ `try?` และไม่มี state แยก | ต้องกำหนดว่าผู้ใช้ควรเห็น rollback สำเร็จ, cleanup ไม่ครบ หรือ retry อย่างไร |
| Save cancellation / folder picker cancellation | HTML มีเพียง normal destination control | cancel จาก folder picker ไม่เปลี่ยน session และไม่สร้าง error | ยังไม่มี decision ว่าต้องมี feedback หรือควรเป็น no-op ต่อไป |

### สรุป Save & Export

Native save path มี preflight, overwrite protection, round-trip validation และ rollback attempt แล้ว แต่ UI ใช้ `lastSaveError` ข้อความเดียวกับ `ready/saved` state ไม่มี typed failure state หรือ recovery action ที่ถูก lock

## 3. Cross-cutting findings

### สิ่งที่มีอยู่แล้ว

- Blocking issues หยุด workflow gate จริงใน source validation และ output verification
- Save ไม่เริ่มเมื่อ output ยังไม่ verified หรือมี blocking issue
- Numbers automation failure มีข้อความ remediation ที่ชี้ไปยัง System Settings
- Multi-format save ใช้ verified rows ชุดเดียวกัน และลบ outputs ที่สร้างเมื่อ save attempt ล้มเหลว
- Source/template collision และ existing destination ถูกตรวจสอบก่อน write

### ช่องว่างเชิง state model

- `VerificationState` มีเพียง `.notStarted` และ `.passed`; blocked และ warning เป็น derived behavior
- `OutputSaveState` มีเพียง `.ready` และ `.saved`; ไม่มี `.saving`, `.failed`, `.rolledBack` หรือ `.partial`
- Warning type มีใน model แต่ยังไม่มี behavior ที่สร้างหรือแสดง warning
- ข้อความ error อยู่ใน string properties (`lastImportError`, `lastTemplateError`, `lastSaveError`) ไม่ได้เป็น typed presentation state
- เมื่อ action ถูก disabled ผู้ใช้บางกรณีเห็นเพียงปุ่มที่กดไม่ได้ โดยไม่เห็นเหตุผลเฉพาะเจาะจง

## 4. คำถามที่ส่งต่อ S7-T02 / S7-T03

ยังไม่ตอบคำถามเหล่านี้ใน S7-T01:

- Generate & Verify ควรแสดง blocking issue รายการเดียวหรือ issue list แบบ Review Files
- Output verification failure ควรแสดง row/column context ระดับใด โดยไม่เปิด full output table
- หลัง failure ผู้ใช้ควรแก้ที่ step ก่อนหน้า, retry action หรือทั้งสองอย่าง
- Save failure ของ Numbers, CSV และ round-trip ควรใช้ visual treatment เดียวกันหรือแยกตาม recovery ที่ทำได้
- Partial-save attempt ที่ cleanup สำเร็จและ cleanup ไม่สำเร็จควรสื่อสารต่างกันอย่างไร
- Folder access error ควรพาผู้ใช้กลับไปเลือก `Destination` ทันทีหรือใช้ข้อความอย่างเดียว

การตอบคำถามเหล่านี้ต้องเกิดใน design checkpoint ที่ผู้ใช้ approve และไม่ควรอนุมานจาก implementation ปัจจุบัน

## S7-T01 Acceptance

- [x] อ่าน lock และ final HTML anchors ที่เกี่ยวข้อง
- [x] ตรวจ native workflow state, gate, error surfaces และ save behavior
- [x] แยก behavior ที่มีจริงออกจาก visual/design behavior ที่ยังไม่ได้ approve
- [x] บันทึก open questions สำหรับ S7-T02 และ S7-T03

Next: `S7-T02 — ออกแบบ blocking error / warning state ของ Generate & Verify`
