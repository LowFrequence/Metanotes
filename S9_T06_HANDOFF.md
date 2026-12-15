# MetaNotes — S9-T06 App Icon & Packaging Handoff

อัปเดต: 2026-12-14
สถานะ: Packaging implementation complete — pending fresh-app Finder/Launchpad review

## เป้าหมายของ S9-T06

เพิ่ม app icon ให้กับ `MetaNotesApp.app` และตรวจว่า packaging metadata ถูกต้อง โดยไม่เปลี่ยน workflow, behavior, geometry หรือ visual direction ของแอป

## สถานะจาก stage ก่อนหน้า

- S9-T04 Visual QA ผ่านแล้วครบทั้ง 6 interfaces
- S9-T05 user-led system test และ workflow corrections ได้รับการยืนยันจาก Head of Design แล้ว
- ผู้ใช้ยืนยันให้เดินหน้า S9-T06
- Release runtime ใช้ CSV-native workflow และไม่เรียก Numbers หรือ `osascript`
- `Save / Export` ใช้ปุ่ม `DESTINATION` เพียงปุ่มเดียวใน action bar
- `DESTINATION` เปิด native Save File dialog และ save ทันทีหลังยืนยัน path
- หลัง save สำเร็จ ปุ่มยังเป็น `DESTINATION` เพื่อ save ไปปลายทางอื่นได้
- `DESTINATION` ใช้ material และขนาดเดียวกับ `Continue` ใน Generate & Verify
- Swift tests ล่าสุดผ่าน `71/71`
- Release artifact ล่าสุดอยู่ที่:
  `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/MetaNotesApp/dist/MetaNotesApp.app`

## Source of truth

ต้องอ่านก่อนแก้ทุกครั้ง:

- `ROADMAP.md`
- `.codex/locks/metanotes-lock.md`
- `STAGE9_T04_HANDOFF.md`
- `MetaNotesApp/PACKAGING_BOUNDARY.md`
- `MetaNotesApp/PACKAGING_RELEASE_WORKFLOW.md`
- `MetaNotesApp/Packaging/build-app.sh`
- `MetaNotesApp/Packaging/Info.plist`

Final HTML locks ของ Stage 2C–2H ยังคงเป็น source of truth ของ workflow และห้ามเปลี่ยน visual direction ระหว่างทำ S9-T06

## Packaging ownership

- Bundle assembly: `MetaNotesApp/Packaging/build-app.sh`
- Bundle metadata: `MetaNotesApp/Packaging/Info.plist`
- Entitlements: `MetaNotesApp/Packaging/MetaNotesApp.entitlements`
- Generated artifact: `MetaNotesApp/dist/MetaNotesApp.app`
- Runtime source: `MetaNotesApp/Sources/MetaNotesApp/`
- Runtime tests: `MetaNotesApp/Tests/MetaNotesAppTests/`

## Current status

- Head of Design confirmed Option 2 as the approved app-icon direction on 2026-12-14.
- Approved source is `MetaNotesApp/Packaging/Resources/MetaNotesApp-icon-source-transparent.png`, with the white canvas removed and transparency preserved outside the icon silhouette.
- The prior RGB source remains as `MetaNotesApp/Packaging/Resources/MetaNotesApp-icon-source.png` for rollback reference only.
- Generated icon resource is `MetaNotesApp/Packaging/Resources/MetaNotesApp.icns`.
- `Packaging/Info.plist` declares `CFBundleIconFile = MetaNotesApp.icns`.
- `Packaging/build-app.sh` validates and copies the icon into the bundle.
- Fresh artifact contains the icon at `Contents/Resources/MetaNotesApp.icns`.
- Remaining gate: user inspection of the fresh `.app` in Finder and Launchpad where supported, including confirmation that no white background remains.

ห้ามสร้าง icon design ใหม่เอง และห้ามนำ screenshot มาใช้เป็น icon โดยไม่มี approval

## งานถัดไปเมื่อได้รับ asset

1. ตรวจชนิดไฟล์ ขนาด และความเหมาะสมของ asset
2. ถ้าได้รับ `.icns` ให้เพิ่มเข้า `MetaNotesApp/Packaging/Resources/` หรือ location ที่ packaging owner กำหนด
3. ถ้าได้รับ source image ให้สร้าง `.icns` ด้วยขั้นตอนที่ตรวจสอบซ้ำได้ และไม่แก้ภาพเกินขอบเขตที่ผู้ใช้อนุมัติ
4. เพิ่ม icon metadata ใน `MetaNotesApp/Packaging/Info.plist`
5. ปรับ `Packaging/build-app.sh` ให้ copy และ validate icon ใน bundle
6. Run `plutil -lint` และตรวจ `Contents/Resources`
7. Run `swift test`
8. Build release artifact ด้วย `bash Packaging/build-app.sh`
9. ตรวจ `Info.plist`, bundle resource และ Finder/Launchpad icon บน fresh artifact
10. รายงาน expected vs observed และรอ user approval

## Acceptance criteria

- icon asset อยู่ใน `.app` bundle จริง
- `Info.plist` ชี้ไปยัง icon อย่างถูกต้อง
- Finder แสดง icon ถูกต้อง
- Launchpad แสดง icon ถูกต้อง ถ้าสภาพแวดล้อมรองรับการตรวจ
- `swift test` ผ่าน
- release packaging ผ่าน
- workflow behavior และ visual hierarchy ไม่เปลี่ยน
- ไม่เพิ่ม dependency ที่ไม่จำเป็น
- ไม่ claim ว่า S9-T06 ผ่านจนกว่าผู้ใช้จะตรวจ artifact จริง

## Skills ที่ต้องใช้

- `metanotes-phase-gate`
- `swift-change-gate`
- `lock-keeper`

ต้องอ่าน `SKILL.md` ของ skills เหล่านี้ก่อนลงมือ และต้องหยุดถามผู้ใช้ถ้า asset หรือ visual decision ยังไม่ชัดเจน
