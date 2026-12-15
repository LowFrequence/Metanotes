# MetaNotes App Interface Blueprint

สถานะ: In progress — เริ่มจาก Add Files

เอกสารนี้เป็น geometry และ component bible สำหรับการตรวจและแก้ native macOS app
โดยยึด final HTML lock เป็น source of truth และใช้ `app-window` เป็นกรอบอ้างอิง
100% เท่านั้น

## Rules of Reference

- ไม่ใช้ `option-stage`, `desktop-surface`, `desktop-bar` หรือพิกัดการวาง app บน desktop surface ในการวัด app interface
- จุดกำเนิดพิกัด `(0, 0)` คือมุมซ้ายบนของ `app-window`
- ขนาด base ของ app-window จาก Stage 2C lock คือ `506 × 420.192 px`
- Native app shell ใช้ scale ที่อนุมัติ `1.3` ได้ขนาดประมาณ `657.8 × 546.25 px`
- ค่าใน blueprint ใช้ base lock ก่อน แล้วจึงคูณ `1.3` เมื่อต้องนำไปวางใน native shell
- ค่าเปอร์เซ็นต์จาก HTML ต้องแปลงเป็นค่าที่อ้างอิงกับ containing block เดิมก่อนนำไปใช้ใน SwiftUI
- ห้ามใช้ nested padding หรือ implicit alignment เป็น source of truth ของตำแหน่งหลัก
- การตรวจ visual ต้องเปรียบเทียบ app-only frame ที่ origin เดียวกันเท่านั้น

## Source Anchor

- HTML lock: `stage2c-option3-monitor-split-v0-13.html`
- App-only visual preview: `stage9-t04-add-files-app-only-blueprint-v0-1.html`
- Measurement overlay: เปิดไว้เป็นค่าเริ่มต้นใน HTML preview และปิดได้สำหรับการดู visual แบบสะอาด
- Native implementation under review: `MetaNotesApp/Sources/MetaNotesApp/ContentView.swift`
- HTML lock state: Add Files / Monitor Split / files visible state
- Native review state: Add Files / empty state หรือ files added stateตาม test case

## Canonical Geometry Contract

ค่าพิกัด target ของทุก interface ถูกเก็บไว้ที่
`STAGE9_T04_GEOMETRY_CONTRACT.js` และใช้ `app-window` เป็น coordinate system เดียวกัน

- ค่า base lock ใน contract เป็น source of truth และห้ามแก้แยกในแต่ละ preview
- ค่า native ทั้งหมด derive จาก base ด้วย `1.3` เท่านั้น
- `observed` จาก live DOM หรือ native screenshot ใช้สำหรับวิเคราะห์ delta เท่านั้น
- observed value ห้ามถูกนำกลับมาแทน target value โดยอัตโนมัติ
- การแก้ Swift ต้องอ้าง contract นี้ ไม่ใช่คำนวณจาก desktop surface หรือ nested container ใหม่

ลำดับการทำงานและ gate ของการนำ contract ไปใช้บันทึกไว้ที่
`STAGE9_T04_P1_MINI_ROADMAP.md`

สถานะการเชื่อมต่อปัจจุบัน: blueprint previews ทั้ง 6 โหลด contract เดียวกันและใช้ contract
กำหนด app frame / scale แล้ว target geometry ของ panel ที่เป็น static ถูกผูกเข้ากับ contract
และ parity matrix ผ่านแล้ว ขั้นถัดไปคือ Swift geometry integration

Parity matrix: `STAGE9_T04_GEOMETRY_PARITY_MATRIX.html`

ผลล่าสุด: `6 interfaces / 52 geometry values / 0 failures`

Swift integration ใช้ `MetaNotesApp/Sources/MetaNotesApp/AppGeometry.swift` เป็น contract กลาง
และ rollout geometry ครบทั้ง 6 interfaces แล้ว; visual approval ยังต้องรอ Head of Design ตรวจ
artifact จริงใน Phase 5

ล่าสุดมีการแก้ Add Files vertical envelope ตาม user-directed correction:
Drop zone top align กับ File panel top และ Drop zone bottom align กับ Next panel bottom
ทั้งใน blueprint target และ Swift implementation

## App Frame

### Base lock

| Element | x | y | width | height |
|---|---:|---:|---:|---:|
| App window | 0 | 0 | 506.00 | 420.19 |
| Window bar | 0 | 0 | 506.00 | 46.22 |
| Window body | 0 | 46.22 | 506.00 | 373.97 |

### Native shell at approved scale

| Element | x | y | width | height |
|---|---:|---:|---:|---:|
| App window | 0 | 0 | 657.80 | 546.25 |
| Window bar | 0 | 0 | 657.80 | 60.09 |
| Window body | 0 | 60.09 | 657.80 | 486.16 |

หมายเหตุ: native implementation ใช้ค่าปัดเป็น `658 × 546` ได้ แต่ต้องรักษาสัดส่วน
จาก base lock เดิม ไม่ใช้ค่าที่วัดจาก desktop surface ซ้ำ

## Add Files — Layout Map

### Body columns

| Column | x | width | Ratio |
|---|---:|---:|---:|
| Drop column | 0.00 | 202.40 | 40% |
| Monitor column | 202.40 | 303.60 | 60% |

ที่ native scale 1.3:

- Drop column: `x 0.00`, width `263.12`
- Monitor column: `x 263.12`, width `394.68`

### Panel coordinates in app-only frame

พิกัดด้านล่างเริ่มจากมุมซ้ายบนของ `app-window` ไม่ใช่ desktop surface

| Component | x | y | width | height | Lock rule |
|---|---:|---:|---:|---:|---|
| Drop zone | 14.17 | 64.44 | 174.06 | 331.46 | horizontal margins use the 40% drop column; top aligns with File panel; bottom aligns with Next panel |
| File panel | 223.65 | 64.44 | 261.10 | 228.71 | monitor padding + `1fr` row |
| Next panel | 223.65 | 316.35 | 261.10 | 79.55 | monitor row `24%` |

ที่ native scale 1.3:

| Component | x | y | width | height |
|---|---:|---:|---:|---:|
| Drop zone | 18.42 | 83.77 | 226.28 | 430.90 |
| File panel | 290.75 | 83.77 | 339.43 | 297.33 |
| Next panel | 290.75 | 411.26 | 339.43 | 103.42 |

### Vertical relationships

- Drop zone top margin inside body: `18.22` base / `23.68` scaled; this matches the monitor top padding
- Drop zone bottom margin inside body: `24.29` base / `31.58` scaled; this matches the monitor bottom padding
- Monitor top padding: `18.22` base / `23.68` scaled
- Monitor bottom padding: `24.29` base / `31.58` scaled
- Gap between file panel and next panel: `23.20` base / `30.16` scaled
- Drop zone top is aligned with the File panel top
- Drop zone bottom is aligned with the Next panel bottom

## Component Specifications

### 1. App window

- Source: `.app-window`
- Background: silver body with charcoal window bar
- Border radius: `10px` base lock
- Native shell: borderless single app surface; HTML desktop background is discarded
- Native shell at `130%` uses the scaled `13px` radius; the native window background must be
  transparent so no square window layer appears outside the rounded app surface
- Ownership: native window container

### 2. Window bar

- Source: `.window-bar`
- Height: `11%` of app window height
- Horizontal padding: `4%` of app window width
- Left control position follows the lock's traffic-light location
- Native traffic lights replace HTML decorative circles
- Center title: `MetaNotes`, uppercase mono lock treatment
- Right menu cue: `•••`
- Window-bar sans glyphs use the lock sans stack (`Outfit`, falling back to `Avenir Next`);
  only the centered app name remains mono
- No second visible menu/design bar

### 3. Drop zone

- Source: `.drop-zone`
- Base frame: `174.06 × 331.46`
- Native frame: `226.28 × 430.90`
- Position is defined by explicit app-only coordinates above
- Border radius: `12px`
- Border: `1px`, ink opacity `0.14`
- Surface: same silver tone as app body
- Depth: inset top highlight and bottom shadow from the lock material language
- Interaction: click to choose source sheets and drag-and-drop target

Internal elements:

- Add glyph: `24 × 24` base lock, orange outline
- Glyph bottom spacing: `7px`
- Title: `Drop source sheets`, `14px` at base lock and `18.2px` at native `130%`
- Subtitle: `CSV / NUMBERS`
- Empty state is centered within the drop zone
- `Drop source sheets` uses the lock sans stack (`Outfit`, falling back to `Avenir Next`) in
  regular weight; it does not use a rounded display face
- The plus glyph, remove glyph, validation glyphs, and Next arrow use the same lock sans stack;
  file labels, metadata labels, and review copy remain in the lock mono stack

### 4. File panel

- Source: `.file-panel`
- Base frame: `261.10 × 228.71`
- Native frame: `339.43 × 297.33`
- Border radius: `13px`
- Background: charcoal
- Border: light line, `1px`
- Material: outer shadow plus inset top-left highlight and bottom-right depth
- Base internal padding: horizontal `10%`, vertical `12%` of the panel containing width
- File list top offset: `13%` of the panel containing width
- Header label: `FILES / n`
- Empty state: `No source sheets added`
- Files-added state: rows with raw filename and validation indicator
- Passed rows use a green circular status icon containing `✓`; blocking rows retain the error icon
- The remove `×` uses the lock color (`rgba(236,239,240,.58)`) and turns orange only while the remove control itself is hovered
- The remove control reserves its locked `7 × 7` slot in every row, even while hidden, so the filename, text baseline, row height, and status icon never move with hover
- The filename uses the lock mono stack at `6px` base (`Menlo` is the native fallback), light
  native rendering, and lock row color opacity `0.78`; it must not inherit a heavier button or
  label weight
- The remove `×` is positioned immediately after the filename and before the status icon
- Hovering a clickable file row adds the lock overlay: a subtle silver surface wash with a
  `1px` top highlight and a `1px` dark lower inset edge; the overlay must not change row height
  or text position

### 5. Next panel

- Source: `.next-panel`
- Base frame: `261.10 × 79.55`
- Native frame: `339.43 × 103.42`
- Border radius: `10px`
- Horizontal internal padding: `9px` base lock
- Right divider: `28%` from right edge, with `8px` top/bottom inset base lock
- Dot pattern: left `8%`, width `53%`, height `48%`
- Dot pattern spacing: `4px × 4px`
- Next control: `30 × 30` base lock
- Indicator dots: `3 × 3` base lock, rounded to the same `4 × 4px` native pixels at `130%`,
  gap `4px`, placed above the control
- Next control uses the Stage 2D lock's raised hardware treatment: silver face, `3px` radius, `1px` ink border, top highlight, bottom inset edge, and a subtle `1px` downward shadow
- Next arrow uses the lock's `→` glyph with the same sans family and a lighter native treatment,
  scaled from `11px` to native `130%`, and remains centered in the fixed `30 × 30` base control
  (`39 × 39` native)
- Add Files empty state keeps the lock-shaped Next control visually active with orange indicator lights; the action remains gated and does not advance without files
- Files with all checks passed use green indicator lights; pending/checking or blocking states use orange indicator lights
- Measurement overlay: panel rectangles and dimension lines use live DOM bounds from the rendered `.drop-zone`, `.file-panel`, and `.next-panel`; the locked values remain the target geometry, while the visible overlay follows the actual box model at each scale

## Add Files States

### Empty

- File label: `FILES / 0`
- File panel message: `No source sheets added`
- Next control: visually active with orange indicator lights, but the action remains gated
- Drop zone: active import target

### Files added

- File label: `FILES / n`
- Rows preserve raw filenames
- Each row shows validation state
- Next control: follows the workflow gate; its indicator lights are green only when every file passes, otherwise orange
- When every file passes, Next advances directly to Columns & Mapping; Review Files remains an internal inline validation state and is not a visible stop in the flow
- Dot/indicator treatment follows the locked HTML cue, with the full dot circles preserved at the pattern boundary

### Review boundary

Inline review behavior belongs to the Stage 2D Review Files lock and is rendered inside the
existing Add Files File panel immediately after each drop is checked. It is not a separate
visible page or app shell. A blocking result exposes its issue detail inline, keeps the file
row selectable across the full row width, and keeps Next indicators orange with the action
gated until all files pass.

## Geometry Acceptance Checks

- [x] Confirm the Add Files app-only HTML preview with Head of Design before using it as the Swift correction reference
- [ ] App-only overlay uses `506 × 420.19` base frame with origin `(0, 0)`
- [ ] Native scaled overlay uses `657.8 × 546.25` frame
- [x] Drop zone matches `x 14.17 / y 64.44 / 174.06 × 331.46` at base
- [ ] File panel matches `x 223.65 / y 64.44 / 261.10 × 228.71` at base
- [ ] Next panel matches `x 223.65 / y 316.35 / 261.10 × 79.55` at base
- [ ] Panel boundaries are compared against app-window edges, never desktop surface edges
- [ ] Empty and files-added states preserve the same panel geometry
- [ ] No Swift correction is accepted until the blueprint and HTML overlay agree

### Measurement Implementation Lock

- [x] The visible Add Files measurement overlay uses live DOM bounds for `.drop-zone`, `.file-panel`, and `.next-panel`.
- [x] The locked geometry values above remain the target contract; live measurements account for border-box, flex/grid rounding, and the active Base/Native scale.
- [x] Dimension lines, labels, and sidebar live values update after scale changes and viewport resize.

## Change Boundary

This document defines the visual geometry contract. It does not authorize a new visual
direction, a change to locked behavior, or a change to raw metadata rules. Swift changes
must follow this blueprint after the blueprint set for all six interfaces is complete.

## Review Files — Blueprint 2

- HTML preview: `stage9-t04-review-files-app-only-blueprint-v0-1.html`
- Source lock: `stage2d-add-files-inline-validation-v1-9.html`
- Reference frame: the same app-only `506 × 420.19` frame as Add Files
- Outer geometry: Drop zone, File panel, and Next panel retain the Add Files coordinates
- Review-specific content: three file rows, two blocking error states, one checking state, selected-row treatment, inline duplicate issue list, disabled Next, and hover-revealed remove control after the filename
- Runtime placement: review is an internal state rendered inside the Add Files File panel; no separate visible Review Files shell is introduced
- Interaction: validation runs automatically after drop; clicking anywhere in a file row selects that file, while the remove control remains its own action
- Measurement overlay: enabled by default and toggleable in the HTML preview

## Columns & Mapping — Blueprint 3

- HTML preview: `stage9-t04-columns-mapping-app-only-blueprint-v0-1.html`
- Source lock: `stage2e-columns-mapping-v1-5.html`
- Reference frame: the same app-only `506 × 420.19` frame as Add Files and Review Files
- Mapping surface: body padding `5% / 7%`, mapping surface inset `4% / 5%`, fixed column-list height `165px`
- Column mini panel: base width `391.64px`, minimum height `21px`; native scale width approximately `509.13px`, height `27.3px`
- Source drop field: base width approximately `165.21px`, which is `42.18%` of the full mini-panel row width; native scale width approximately `214.78px`, with the same ratio
- Locked components: inline rename, always-visible drag handles, exact source mapping control, protected required columns, Add New Column, Preset control, and Continue action
- Measurement overlay: enabled by default and toggleable in the HTML preview

## Q & Auto-fill — Blueprint 4

- HTML preview: `stage9-t04-q-autofill-app-only-blueprint-v0-1.html`
- Source lock: `stage2f-q-autofill-v0-4.html` (Alternate A)
- Reference frame: the same app-only `506 × 420.19` frame as the previous interfaces
- Q surface: body padding `5% / 7%`, surface inset `4.5% V / 5% H`, fixed app-only surface `435.16 × 323.37`
- Content split: Q input and Auto-filled fields use a `.92fr / 1.08fr` grid with a `5%` gap
- Q input: optional black field, default value `00`, orange `Q` prefix, and quiet grille below the field
- Auto-fill: `Camera Name` and `Camera Angle`, green indicators and values `A / B / I`
- Actions: `← Columns & Mapping` and Continue arrow remain at the lower action seam
- Measurement overlay: enabled by default and toggleable in the HTML preview; dynamic boxes show Q field and Auto-fill panel dimensions in app-window coordinates
- Behavior lock: Q accepts blank or one-to-three digits; invalid input disables Continue; auto-fill remains presentation-only and does not edit source metadata

## Generate & Verify — Blueprint 5

- HTML preview: `stage9-t04-generate-verify-app-only-blueprint-v0-1.html`
- Source lock: `stage2g-generate-verify-v0-11.html`
- Reference frame: the same app-only `506 × 420.19` frame as the previous interfaces
- Verify surface: body padding `5% / 7%`, surface inset `4.5% V / 5% H`, fixed app-only surface `435.16 × 323.37`
- Output summary: filename `Shot Log Q05`, separate `Rows` and `Columns` panels with values `221` and `32`
- Verification report: `Source values` raw `100%`, `Row count` `221 / 221`, `Duplicate check` `Passed`, and `Sort order` `A–Z / roll / clip`
- Action states: ready state shows `Generate & Verify`; passed state shows `Continue` to Save / Export
- Measurement overlay: enabled by default and toggleable in the HTML preview; dynamic boxes show output summary and verification report bounds in app-window coordinates
- Behavior lock: this surface reports the verification checkpoint only; it does not show a full output table or alter source values
- Shared panel contract: Generate & Verify and Save & Export use the same `0.9fr / 1.1fr` content split and vertical groove axis; only the inner content changes between states.

## Save & Export — Blueprint 6

- HTML preview: `stage9-t04-save-export-app-only-blueprint-v0-1.html`
- Source lock: `stage2h-save-export-v0-3.html`
- Reference frame: the same app-only `506 × 420.19` frame as the previous interfaces
- Export surface: body padding `5% / 7%`, surface inset `4.5% V / 5% H`, fixed app-only surface `435.16 × 323.37`
- Verified output: `Shot Log Q05` with ready-to-save status
- Format controls: `Numbers` and `CSV` selected by default; each shows the exact output filename `Shot Log Q05.numbers` and `Shot Log Q05.csv`
- Destination: one compact `Destination` button; default behavior remains same folder as source without showing that phrase in the interface
- Action states: save action reflects the number of selected formats; normal state is `Save 2 files`; completed state is `Saved`
- Measurement overlay: enabled by default and toggleable in the HTML preview; dynamic boxes show verified output, save formats, and format option bounds in app-window coordinates
- Behavior lock: this blueprint covers the locked normal save path only; detailed warning and failure states remain outside this visual confirmation step

## Blueprint Track Completion

- Confirmed: All six locked workflow interfaces now have app-only HTML blueprints with `app-window` as the 100% reference frame.
- Confirmed: Each blueprint includes a measurement overlay, Base lock view, and Native 130% view for visual comparison.
- Confirmed: The six blueprints are the geometry bible for the next Swift correction pass; no Swift layout change is included in this document.
- Next: P1 returns to Add Files visual fidelity, starting with divider material, analog depth, dot-pattern fidelity, and remaining panel details.
