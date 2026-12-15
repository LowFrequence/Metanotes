คุยต่อโปรเจกต์ MetaNotes โดยเริ่ม `S9-T06: App Icon & Packaging Metadata`

ให้สื่อสารภาษาไทยเท่านั้น

ก่อนทำอะไร ให้อ่านไฟล์ต่อไปนี้ให้ครบ:

- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/S9_T06_HANDOFF.md`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/ROADMAP.md`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/.codex/locks/metanotes-lock.md`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/MetaNotesApp/PACKAGING_BOUNDARY.md`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/MetaNotesApp/PACKAGING_RELEASE_WORKFLOW.md`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/MetaNotesApp/Packaging/build-app.sh`
- `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/MetaNotesApp/Packaging/Info.plist`

ต้องเรียกใช้ skills ทุกครั้งที่แก้งาน:

- `metanotes-phase-gate`
- `swift-change-gate`
- `lock-keeper`

## สถานะปัจจุบัน

- S9-T04 Visual QA ผ่านแล้วครบ 6 interfaces
- S9-T05 user-led system test และ workflow corrections ได้รับการยืนยันแล้ว
- งานถัดไปคือ S9-T06 app icon และ packaging metadata
- Swift tests ล่าสุดผ่าน `71/71`
- Release artifact:
  `/Users/peacestudio/Desktop/_Active Work/Vibe Coding/MetaNotes/MetaNotesApp/dist/MetaNotesApp.app`

## ขอบเขต S9-T06

เพิ่ม app icon ให้กับ `.app` และตรวจ packaging metadata เท่านั้น

ห้าม:

- สร้าง visual direction ใหม่เอง
- เปลี่ยน workflow หรือ UI behavior
- เปลี่ยน geometry ของ app shell
- เปลี่ยน final HTML lock
- แก้ runtime ที่ไม่เกี่ยวกับ packaging
- claim approval แทน Head of Design

## Blocker ที่ต้องตรวจเป็นอันดับแรก

ใน workspace ยังไม่มี approved app icon asset (`.icns`, `.svg` หรือ `.png` ที่ระบุชัดว่าเป็น icon) และไฟล์ใน `Design REF/` เป็น screenshots ไม่ใช่ icon source

ดังนั้นให้ทำตามลำดับนี้:

1. ตรวจค้น asset ที่มีอยู่จริงใน workspace
2. ตรวจ `Info.plist` และ `build-app.sh`
3. รายงาน expected vs observed
4. ถ้ายังไม่มี approved asset ให้หยุดและขอผู้ใช้ส่ง asset หรือระบุไฟล์ที่อนุมัติ
5. ห้ามสร้าง icon ขึ้นมาเองเพื่อเดินงานต่อ

## Acceptance criteria

- icon อยู่ใน bundle จริง
- metadata ถูกต้อง
- Finder/Launchpad แสดง icon ถูกต้อง
- `swift test` และ release build ผ่าน
- ไม่มี behavior change
- รอผู้ใช้ตรวจ fresh `.app` และอนุมัติ S9-T06 ก่อนเดิน S9-T07

ประโยคเริ่มต้นที่ควรตอบ:

`อ่าน S9-T06 handoff, roadmap, lock และ packaging boundary ครบแล้ว กำลังตรวจ approved icon asset กับ packaging owner ก่อนลงมือ และจะหยุดทันทีหากยังไม่มี asset ที่อนุมัติครับ`
