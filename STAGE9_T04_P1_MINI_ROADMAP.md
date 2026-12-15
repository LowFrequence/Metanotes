# S9-T04 P1 Geometry-First Mini Roadmap

สถานะ: Active — Phase 1 กำลังเริ่ม

เป้าหมายของ mini roadmap นี้คือหยุดการแก้สัดส่วนแบบไป-กลับระหว่าง base lock, blueprint และ native app แล้วเปลี่ยนเป็นระบบที่มี geometry contract กลางชุดเดียว

## หลักยึด

- `app-window` คือกรอบอ้างอิง 100%
- ค่า base lock ที่ Head of Design ยืนยันแล้วเป็นค่าหลักและห้ามเปลี่ยนเอง
- Native shell ใช้ `base × 1.3` เท่านั้น
- ค่าพิกัดหลักของแต่ละ interface ต้องมาจาก geometry contract เดียวกัน
- Live DOM measurement ใช้ตรวจ observed result เท่านั้น และห้ามเขียนทับ target geometry
- ห้ามแก้ workflow behavior, raw metadata rule หรือ visual direction ระหว่างงาน geometry
- ทุก interface ต้องผ่านการตรวจ base / native ก่อนถึงจะนำ geometry ไปใช้ใน Swift

## Phases

### Phase 0 — Freeze confirmed measurements

สถานะ: เสร็จแล้ว

- [x] สรุปและยืนยัน measurement ของทั้ง 6 interfaces จาก final lock
- [x] ตัด desktop surface ออกจากทุกค่าที่ใช้ในงาน
- [x] ยืนยัน app frame base `506 × 420.192`
- [x] ยืนยัน native scale `1.3`

Gate: ใช้ค่าที่ล็อกแล้วเท่านั้น ห้ามปรับตัวเลขจาก screenshot ของ native app กลับไปเป็น source ใหม่

### Phase 1 — Create canonical geometry contract

สถานะ: กำลังทำ

- [x] สร้าง `STAGE9_T04_GEOMETRY_CONTRACT.js`
- [ ] ตรวจค่า base ของทุก interface ให้ตรงกับ blueprint bible
- [x] derive native geometry จาก base ด้วย helper เดียวกัน
- [x] แสดง base / native / delta ใน `STAGE9_T04_GEOMETRY_PARITY_MATRIX.html`
- [x] เชื่อม contract loader และ app-frame synchronization เข้า blueprint previews ทั้ง 6
- [x] ผูก target panel geometry ของ Review, Columns, Q, Generate และ Save เข้ากับ contract
- [x] คง Add Files เป็น live DOM measurement ตาม measurement lock เดิม

Gate: ไม่มีไฟล์ใดประกาศค่าพิกัดหลักซ้ำเองโดยไม่อ้าง contract

### Phase 2 — Geometry parity matrix

สถานะ: เสร็จแล้ว

- [x] รัน matrix ของทั้ง 6 interfaces ที่ Base 100% และ Native 130%
- [ ] แยก `target`, `observed`, และ `delta` ให้เห็นชัด
- [x] ตรวจ outer frame, surface, panel, mini-panel และ field ที่มี measurement lock
- [x] หยุดทันทีเมื่อพบ delta ที่เกิดจาก source geometry ไม่ใช่ rounding — matrix ผ่าน ไม่มี failure

Gate: contract parity ผ่าน `6 interfaces / 52 geometry values / 0 failures`; observed DOM parity จะตรวจระหว่าง Swift integration และ visual QA

### Phase 3 — Swift geometry integration

สถานะ: Complete — Add Files geometry integration pass เสร็จแล้ว

- [x] สร้าง `AppGeometry.swift` เป็น Swift-side geometry contract ที่ derive จาก base lock ด้วย `1.3`
- [x] นำค่า Add Files contract ไปใช้เป็น explicit rect ใน Swift
- [x] เอา nested `GeometryReader` และ percentage frame ออกจากการเป็น source of truth ของตำแหน่งหลัก
- [x] ไม่เพิ่ม GeometryReader ใหม่ใน Add Files geometry path
- [x] ไม่แตะ state model และ workflow behavior

Gate: Swift ใช้ geometry ชุดเดียวกับ blueprint และไม่มีการแก้ตัวเลขเฉพาะหน้าในแต่ละ surface
Phase นี้จบด้วย compile / test / build evidence เท่านั้น ยังไม่เปิดให้ Head of Design ตรวจ visual

Evidence: เพิ่ม `AppGeometryTests` ผ่าน `3/3`, Swift package compile ผ่าน, focused smoke test เดิมผ่าน
`1/1`, และ release `.app` build สำเร็จ การเปิด artifact ก่อนหน้านี้เป็น engineering smoke check
เท่านั้น ไม่ใช่ visual review และไม่ใช่ approval

Phase 4 ยังไม่เริ่ม — รอ Head of Design คอนเฟิร์มก่อน

### Phase 4 — Interface rollout

สถานะ: Complete — Swift geometry rollout ครบทั้ง 6 interfaces

- [x] Add Files — ใช้ explicit native panel rects จาก contract
- [x] Review Files — ใช้ Add Files outer geometry ตาม lock เดิม
- [x] Columns & Mapping — ใช้ locked surface และ content inset
- [x] Q & Auto-fill — ใช้ locked surface และ content inset
- [x] Generate & Verify — ใช้ locked surface และ content inset
- [x] Save / Export — ใช้ locked surface และ content inset
- [x] Compile, geometry tests, behavior smoke test และ release build ผ่าน
- [x] ตรวจไม่พบ `GeometryReader` ใน `ContentView.swift`

แต่ละ interface จะทำตามวงจร implementation: implement → compile/test → geometry check → build
โดยยังไม่เปิด user-led visual review ระหว่าง Phase 3–4

Gate: ผ่านแล้ว — geometry rollout ครบทั้ง 6 interfaces; Phase 5 เท่านั้นที่เป็น user-led visual QA

### Phase 5 — User-led visual QA

สถานะ: Active — Columns & Mapping interface รอเริ่มการตรวจโดย Head of Design

Current correction: Add Files vertical envelope ถูกแก้ตาม user direction ให้ Drop zone top
align กับ File panel top และ Drop zone bottom align กับ Next panel bottom; รอ visual recheck
จาก Head of Design บน release artifact

Latest correction: files-added state ปรับ passed status เป็น checkmark, วาง remove `×` ต่อจาก
ชื่อไฟล์ก่อน status icon, ทำ Next empty state ให้เป็นปุ่ม visual active พร้อมไฟสีส้ม,
เปลี่ยนไฟเป็นสีเขียวเมื่อทุกไฟล์ผ่าน, คงสีส้มเมื่อ pending/checking/error และแก้ dot pattern
ไม่ให้จุดขอบขวาถูก crop

Latest visual-fidelity correction: remove `×` now reserves its fixed lock-sized slot in every
row, uses the lock's neutral color until the control itself is hovered, and no longer changes
row height or filename position. The Add Files Next control now uses a dedicated raised
hardware style matching Stage 2D v1.9, including the lock arrow scale and edge treatment.

Latest hover/type correction: clickable file rows now receive the Stage 2D hover overlay
(surface wash, top highlight, and lower inset edge) without changing their geometry. The Drop
source sheets title now uses the lock's sans fallback (`Avenir Next`) in regular weight with
the locked negative tracking instead of SwiftUI's rounded medium face.

Latest shell/type-scale correction: the Drop source sheets title now scales from the lock's
`14px` base size to `18.2px` at native `130%`. The native window is transparent and clips to
the scaled `13px` lock corner radius so a square outer layer cannot show behind the rounded app
surface.

Latest Add Files font audit: all sans glyphs on the page now use the lock sans fallback
(`Avenir Next`) — menu cue, plus, remove, validation marks, and Next arrow — while labels,
filenames, and review text retain the lock mono stack. Both Next indicator lights now use the
same rounded native `4 × 4px` size to eliminate subpixel size mismatch.

Latest filename/arrow correction: file names now use explicit regular `Menlo` at the lock's
`6px` base size scaled to native `130%`, avoiding the heavier implicit SwiftUI monospaced face.
The Next button uses the lock's `→` glyph in bold Avenir Next at the native-scaled `11px` size.

Latest weight correction: the filename now uses a light Menlo rendering and the lock's `0.78`
row opacity instead of full white. The Next arrow now uses regular Avenir Next and the same
reduced ink opacity, keeping the lock glyph and position while removing the excessive visual weight.

Add Files visual gate: Confirmed by Head of Design on 2026-12-09. Empty and files-added states
are locked at native `130%`, including shell corners, panel geometry, row hover overlay, remove
placement, typography, status marks, indicator lights, dot pattern, and raised Next control.
The next interface remains pending user instruction; do not advance automatically.

Current interface: Columns & Mapping — started on 2026-12-10. Review Files remains an internal
workflow state inside the existing File panel, not a separate visible app page. The real-app
review must follow `stage2e-columns-mapping-v1-5.html` and the confirmed Blueprint 3, remain
user-led, and wait for the user's requested action or surface.

Evidence: release artifact แสดง `FILES / 3` จาก A/B/I CSV fixtures, ทุกไฟล์มี `✓` สีเขียว,
Next indicators เป็นสีเขียว และ dot pattern แสดงจุดเต็มขอบขวา; geometry tests `5/5`,
focused workflow tests `2/2`, และ release build ผ่าน

Latest behavior correction: source-file validation remains automatic after drop. Blocking issue
detail now appears inline in the existing Add Files File panel, Next is disabled while any
blocking issue exists, and the entire file row selects the file instead of only the filename
area. When every file passes, Next advances directly to Columns & Mapping. No separate visible
Review Files shell is introduced.

Transition confirmation: Head of Design accepted the Add Files inline validation behavior and
requested the next interface. No visual approval has been inferred for Columns & Mapping.

Latest implementation correction: Columns & Mapping now uses a dedicated lock-shaped surface
instead of the generic Foundation Surface. The Swift presentation follows the Stage 2E v1.5
component structure: preset control, output/source headers, fixed column-list height, scaled
mini-panel rows, drag handles, lock-style source mapping fields, protected remove controls, Add
New Column, and the lower Continue seam. Advancing from a fully passed Add Files state loads the
bundled default Shot Log template; exact source-header matches remain automatic and unmatched
fields remain user-selectable. Mapping logic is otherwise unchanged; visual approval remains open.

Latest lock-parity correction: native source menus were replaced with custom downward-opening
mini-panel dropdowns with orange hover borders; mapping rows now use analog inset/highlight/shadow
material; Continue reuses the Add Files raised hardware button treatment without indicator lights;
and the preset field/menu now use the lock-style inner highlight and downward anchoring. Release
compile and `65/65` tests pass; loaded-state visual approval remains open.

Latest interaction correction: preset and source dropdowns now use one shared open-state owner so
only one menu can be open at a time; menu overlays are anchored below fixed fields; removable row
`×` controls turn orange on hover; and row drag/drop is connected to `moveOutputColumn` for vertical
reordering. Release compile and `65/65` tests pass; user-led visual and interaction approval
remains open.

Latest runtime correction: automatic Numbers template inspection now keeps the temporary Numbers
document behind MetaNotes and restores the prior frontmost state; source menus have a scrollable
max-height panel with the outer list clip disabled on macOS 14+; preset menu material is opaque
solid silver; and drag begins from the visible four-dot handle. Source dropdown options remain
derived from imported `session.sourceHeaders`. Numbers read, release compile, and `65/65` tests
pass; clean real-app interaction review remains open.

Direction reset: the outer list clip exception was removed because it exposed all output columns.
The output list is restored to the locked seven-row viewport; source menus now render at the
boundary level from field anchors with independent scrolling and solid panel material; preset menu
material is explicitly opaque; and Numbers uses hidden-open JXA properties. Release compile and
`65/65` tests pass; clean real-app drop verification remains open.

Clean artifact recheck: the previously open process was an older release artifact and still showed
the pre-reset row spill, so it was not accepted as evidence. The current release artifact was
rebuilt and relaunched cleanly; it opens at Add Files empty state with no assistant-imported file
and no assistant-advanced workflow. The bundled default template is present. A fresh `swift test`
runner built but did not return results in this environment and was stopped; the authoritative
prior run remains `65/65` passed. Loaded Columns & Mapping review remains pending user action.

Interaction repair: preset and source menus now share one boundary-level hit-tested overlay with
automatic outside dismissal. Preset material is an opaque silver compositing group, source menu
height uses the native app-body bottom plus an explicit bottom margin, source selection commits
through `setOutputColumnSource`, and the visible drag handle uses a direct gesture to reorder rows
through `moveOutputColumn`. Targeted reorder test, release build, packaging, and bundled-template
checks passed. Fresh artifact opens cleanly at Add Files; loaded Columns & Mapping verification
remains user-led and pending.

Final interaction correction: source menu height now ends at the exact midpoint between the Add New
Column action seam bottom and the app-shell bottom, using a published action-seam anchor. Reorder
now uses a zero-distance high-priority gesture on the visible handle so the enclosing ScrollView
cannot consume the drag before `moveOutputColumn` runs. Targeted reorder test, release build,
packaging, and clean artifact launch passed; loaded-state user verification remains pending.

Artifact investigation: the release artifact was not the cause of the failed reorder report. A
freshly opened current `dist/MetaNotesApp.app` accepted a real handle drag and moved the first row
to the fifth position. The remaining menu-edge issue was caused by the runtime action anchor being
unavailable, so the midpoint calculation used the app bottom; the fallback now uses the mapping
surface/action seam bottom before calculating the midpoint. Targeted test, release package, and
fresh launch passed; final loaded-state visual verification remains user-led.

Columns & Mapping visual gate: Confirmed by Head of Design on 2026-12-10 after the fresh artifact
review. The fixed seven-row viewport, custom dropdowns, reorder interaction, dropdown endpoint, and
analog mini-panel material are accepted. The next interface is Q & Auto-fill; begin only from the
Stage 2F lock and Blueprint 4.

Current interface: Q & Auto-fill — implementation begins on 2026-12-10. The Q field remains
optional with default `00`; Camera Name and Camera Angle remain system-generated green values. The
real-app review will be user-led after a fresh release build and will not advance to Generate &
Verify automatically.

### S9-T04 Phase 5 Q & Auto-fill Visual Approval

- [x] Head of Design approved Q & Auto-fill after the analog material and divider corrections.
- [x] Shared silver analog material is now used by Q & Auto-fill and Columns & Mapping.
- [x] Q vertical groove spans the content between the header and action dividers.
- [x] Header bottom divider reaches the panel edges without overflowing the rounded surface.
- [x] Focused tests `2/2`, release build, bundled-resource check, and fresh artifact launch passed.
- [x] Next interface: Generate & Verify.

Phase 5 transition: Q & Auto-fill is complete. Generate & Verify was the next interface and was
approved by Head of Design after the connected divider and status-row corrections.

### S9-T04 Phase 5 Generate & Verify Visual Approval

- [x] Connected analog dividers reach the locked panel endpoints.
- [x] Verification header has no global `READY`; each row keeps its own status.
- [x] Result-message panel removed; inline blocking details remain only when required.
- [x] Next interface: Save & Export.

Current interface: Save & Export — implementation begins from Stage 2H lock and Blueprint 6.

### S9-T04 Phase 5 Save & Export Visual Approval

- [x] Head of Design approved Save & Export after the shared groove alignment and native font-weight correction.
- [x] Generate & Verify and Save & Export use the same semibold output-name treatment.
- [x] Release artifact rebuilt and focused workflow tests passed.

S9-T04 visual approval was completed by Head of Design on 2026-12-12.

### S9-T04 Overall Runtime & Shell Correction

- [x] Removed the duplicate native title-bar surface so the custom MetaNotes menu bar is the only visible app bar.
- [x] Save & Export uses CSV only and selects CSV by default.
- [x] CSV template inspection, source processing, and save run natively without Numbers or `osascript`.
- [x] Added centered circular Reset control to every interface except Add Files; reset returns to blank Add Files.
- [x] Full Swift test suite passed `66/66`, release build passed, and the fresh artifact showed the corrected shell.
- [x] Final shell correction removes the native titlebar frame itself; Numbers runtime integration is removed from the current release path.

Real-app workflow operation and system testing remain user-led in S9-T05.

## S9-T05 CSV-Native Runtime Migration

- [x] เปลี่ยน runtime template เป็น `Brief/Shot Log Template/Shot Log Template.csv`
- [x] อ่าน title row, exact headers, 32 columns และ `VFX` ด้วย Swift โดยตรง
- [x] สร้าง CSV จาก verified rows โดยไม่เรียก Numbers หรือ `osascript`
- [x] คง raw-value fidelity, title row, collision protection และ round-trip validation
- [x] เปลี่ยน default export และ reset state เป็น CSV-only
- [x] Swift tests ผ่าน `58/58`
- [ ] ทดสอบ workflow จริงบน release `.app` ด้วย fixture A/B/I แบบ user-led ใน S9-T05

สถานะ: migration ฝั่ง engineering เสร็จแล้ว; รอ user-led system test ของ S9-T05

- [x] ให้ Head of Design ตรวจทีละ interface
- [x] ทำเฉพาะ action ที่ผู้ใช้สั่ง
- [x] รายงาน expected vs observed เมื่อพบความต่าง
- [x] รอ approval หรือรายการแก้ไขก่อน surface ถัดไป
- [x] ปิด S9-T04 หลังได้รับการยืนยันว่า interface ทั้งหมดถูกต้อง

## Stop conditions

- พบว่า base lock กับ blueprint bible ไม่ตรงกัน
- พบว่า native ต้องใช้ค่าที่ไม่ใช่ `base × 1.3`
- ต้องสร้าง visual direction ใหม่เพื่อแก้ความต่าง
- การแก้ geometry เริ่มกระทบ workflow behavior หรือ raw metadata rule

เมื่อเกิด stop condition ให้หยุดที่ interface นั้นและนำ `expected / observed / root cause` กลับมาให้ตัดสินใจก่อน

## Source files

- Geometry contract: `STAGE9_T04_GEOMETRY_CONTRACT.js`
- Master bible: `STAGE9_T04_APP_INTERFACE_BLUEPRINT.md`
- Roadmap: `ROADMAP.md`
- Locked decisions: `.codex/locks/metanotes-lock.md`
