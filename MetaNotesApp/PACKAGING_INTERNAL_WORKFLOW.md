# MetaNotes Internal Team Distribution

สถานะ: Internal Use เท่านั้น

เอกสารนี้เป็น workflow สำหรับส่ง MetaNotes ให้ทีม trusted 2–3 คนบน Apple Silicon Mac โดยไม่ใช้ Developer ID certificate, private key, notarization หรือ external distribution credentials

## ขอบเขต

- รองรับ macOS `13.0` ขึ้นไป
- artifact ปัจจุบันเป็น `arm64` สำหรับ Apple Silicon เท่านั้น
- แจกเป็น `.zip` ที่สร้างจาก fresh `.app`
- ใช้ ad-hoc signature เพื่อ seal bundle ภายในเครื่อง
- ห้ามอ้างว่า artifact ผ่าน Developer ID signing, notarization หรือ Gatekeeper approval

## สร้าง package

รันจาก `MetaNotesApp/`:

```sh
Packaging/internal-release.sh
```

ผลลัพธ์:

- `dist/MetaNotesApp-internal-arm64-v0.1.0.zip`
- `dist/MetaNotesApp-internal-arm64-v0.1.0.zip.sha256`

Script จะ build fresh `.app`, ตรวจ architecture, ad-hoc sign executable และ bundle, verify signature, สร้าง archive และเขียน SHA-256 checksum

## วิธีติดตั้งสำหรับทีม

1. ดาวน์โหลด `.zip` และตรวจ SHA-256 ถ้ามีการส่ง checksum แยกไฟล์
2. แตกไฟล์แล้วลาก `MetaNotesApp.app` ไปที่ `Applications`
3. เปิดด้วยคลิกขวา `Open` ครั้งแรก
4. ถ้า macOS block ให้ไปที่ `System Settings → Privacy & Security` แล้วกด `Open Anyway` สำหรับแอปนี้
5. เปิดแอปใหม่ตามปกติหลังจากอนุญาตครั้งแรก

ไม่ควรปิด Gatekeeper ทั้งระบบ และไม่ควรใช้คำสั่ง bypass ที่เปลี่ยน security policy ของเครื่องโดยรวม

## ข้อจำกัด

- ผู้รับต้องเป็นทีม trusted และยอมรับ first-launch approval ของ macOS
- Artifact นี้ไม่เหมาะกับการเผยแพร่สาธารณะหรือส่งให้ผู้ใช้นอกทีม
- Intel Mac ยังไม่อยู่ใน scope; หากต้องรองรับให้เปิดงานแยกสำหรับ Universal binary
- การอัปเดตแต่ละครั้งต้องสร้าง archive ใหม่และตรวจ checksum ใหม่

## Verification evidence

```sh
codesign --verify --deep --strict MetaNotesApp.app
shasum -a 256 MetaNotesApp-internal-arm64-v0.1.0.zip
```

`codesign` ที่ผ่านใน workflow นี้เป็น ad-hoc local verification เท่านั้น ไม่ใช่หลักฐานของ Developer ID หรือ notarization
