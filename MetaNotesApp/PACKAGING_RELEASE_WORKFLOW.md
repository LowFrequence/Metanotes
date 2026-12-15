# MetaNotes Signing, Archive, and Notarization Workflow

สถานะ: workflow ถูกกำหนดใน S8-T05; เป็น optional future path สำหรับ external binary distribution

## Scope ปัจจุบัน

MetaNotes ใช้สำหรับ `Internal Use / Open Source` และไม่จำเป็นต้องมี Developer ID หรือ notarization เพื่อเดินหน้าการพัฒนาและการใช้งานภายในบนเครื่องที่ trusted

workflow นี้ยังคงเก็บไว้เพื่อรองรับอนาคต หากต้องแจก prebuilt `.app` ให้ผู้ใช้นอกทีม โดยไม่ต้องออกแบบ packaging ใหม่

## จุดเริ่มต้นเดียว

รันจาก `MetaNotesApp/`:

```sh
NOTARY_PROFILE="ชื่อโปรไฟล์ใน Keychain" Packaging/release.sh
```

`Packaging/release.sh` จะทำงานตามลำดับนี้:

1. ตรวจ `Developer ID Application` identity ใน keychain
2. ตรวจ `NOTARY_PROFILE` ผ่าน `xcrun notarytool history`
3. เรียก `Packaging/build-app.sh` เพื่อสร้าง release `.app`
4. sign executable และ app bundle ด้วย hardened runtime
5. ตรวจ signature ด้วย `codesign --verify --deep --strict`
6. สร้าง `dist/MetaNotesApp-signed.zip`
7. submit archive ไป Apple Notary Service และรอผล
8. staple ticket ลง `.app` และ validate ticket
9. สร้าง `dist/MetaNotesApp-notarized.zip` เป็น archive สุดท้าย

ถ้าข้อใดข้อหนึ่งในขั้น preflight ไม่ผ่าน script จะหยุดก่อน signing และไม่รายงานว่า artifact พร้อม distribution

## Credential และ dependency ที่ต้องมี

- Apple Developer Program team ที่มีสิทธิ์สร้าง Developer ID certificate
- `Developer ID Application` certificate พร้อม private key ใน keychain ของเครื่อง build
- Team ID ของ Apple Developer team
- Notary credential ที่เก็บใน Keychain ผ่าน `xcrun notarytool store-credentials`
- สิทธิ์ network ไป Apple Notary Service ตอน submit และรอผล
- Xcode Command Line Tools ที่มี `codesign`, `xcrun notarytool`, `xcrun stapler` และ `ditto`

ตัวอย่างการเก็บ credential แบบไม่ใส่ secret ลง repository:

```sh
xcrun notarytool store-credentials "metanotes-notary" \
  --apple-id "developer@example.com" \
  --team-id "TEAM_ID" \
  --password "APP_SPECIFIC_PASSWORD"
```

หรือใช้ App Store Connect API key ผ่านตัวเลือกของ `notarytool store-credentials` ตาม credential policy ของทีม โดยชื่อ profile ที่ได้ต้องส่งผ่าน `NOTARY_PROFILE`

## Identity selection

โดยปกติ script จะเลือก identity แรกที่ชื่อขึ้นต้นด้วย `Developer ID Application:` สามารถระบุให้ชัดเจนได้ด้วย:

```sh
DEVELOPER_ID_IDENTITY="Developer ID Application: Example Company (TEAM_ID)" \
NOTARY_PROFILE="metanotes-notary" \
Packaging/release.sh
```

ห้ามใช้ `Apple Development` identity แทน `Developer ID Application` สำหรับ distribution workflow นี้

## Current environment result

จากการตรวจ S8-T05 พบเพียง `Apple Development: pw.deel@gmail.com (YZ67HVM4RY)` และยังไม่พบ `Developer ID Application` identity อีกทั้งยังไม่มี `NOTARY_PROFILE` ที่ยืนยันได้ จึงยังไม่ทำการ sign, submit หรือ notarize artifact ใด ๆ

ข้อจำกัดนี้ไม่ใช่ blocker ของ Internal Use / Open Source scope แต่จะต้องแก้ก่อนแจก prebuilt binary ให้ผู้ใช้นอกทีม
