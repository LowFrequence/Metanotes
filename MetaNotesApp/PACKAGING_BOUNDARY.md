# MetaNotes Packaging Boundary

สถานะ: boundary กำหนดใน S8-T03 และ assembly path implement แล้วใน S8-T04

เอกสารนี้กำหนด ownership ระหว่าง Swift Package กับ macOS application bundle โดยไม่เปลี่ยน workflow หรือ behavior ของแอป

## Ownership

- `Package.swift` เป็น source of truth ของ Swift sources, executable target, test target และ deployment target
- `Sources/MetaNotesApp/` เป็น source ของ runtime behavior เท่านั้น และไม่ถือความรู้เรื่อง `.app` layout, signing หรือ notarization
- `Tests/MetaNotesAppTests/` เป็น source ของ regression tests และยังรันผ่าน `swift test` ได้โดยไม่ต้องสร้าง `.app`
- `Packaging/Info.plist` เป็น source ของ bundle metadata และ launch metadata
- `Packaging/MetaNotesApp.entitlements` เป็น source ของ signing entitlements
- `Packaging/build-app.sh` เป็นจุดประกอบ release executable กับ bundle metadata
- `Packaging/release.sh` เป็นจุดเริ่มต้นของ signing, archive, notarization และ stapling
- `.build/` เป็น build output ของ Swift Package และไม่ใช่ application bundle
- `dist/` จะเป็น generated distribution output ของ S8-T04 เป็นต้นไป ไม่ใช่ source ที่ runtime แก้ไข
- `Packaging/internal-release.sh` เป็นจุดสร้าง archive สำหรับทีม trusted ภายใน โดยไม่ใช้ Developer ID credential

## Build and assembly boundary

ลำดับที่กำหนดไว้คือ:

1. `swift test` ตรวจ source และ regression suite
2. `swift build -c release` สร้าง executable จาก Swift Package
3. `Packaging/build-app.sh` ประกอบ executable กับ `Info.plist` เป็น `MetaNotesApp.app` ใน `dist/`
4. `Packaging/release.sh` ทำ signing, archive, notarization และ stapling ใน S8-T05
5. Gatekeeper assessment อยู่ใน S8-T06 เท่านั้น

การสร้าง `.app` จะไม่ถูกฝังเข้า `Package.swift` และจะไม่ทำให้ test ต้องพึ่ง bundle, signing identity หรือ credential ภายนอก

## Expected app layout

```text
MetaNotesApp.app/
└── Contents/
    ├── Info.plist
    ├── MacOS/
    │   └── MetaNotesApp
    └── Resources/
```

S8-T03 กำหนด boundary และ metadata source; S8-T04 เป็น task แรกที่สร้าง directory นี้เป็น artifact จริง

## Current metadata boundary

- Display name: `MetaNotes`
- Executable name: `MetaNotesApp`
- Minimum macOS: `13.0`, ตรงกับ `Package.swift`
- Working bundle identifier: `com.peacestudio.MetaNotesApp`
- Current version: `1.0.0` / build `1`
- ไม่มี Apple Events usage description ใน `Info.plist`; current runtime เป็น CSV-native และไม่ใช้ Numbers automation
- ยังไม่เปิด App Sandbox และ entitlements จึงเป็น dictionary ว่างในขอบเขตปัจจุบัน

Bundle identifier และ version เป็น metadata ที่รวมศูนย์อยู่ใน `Packaging/Info.plist`; ก่อน signing จริงให้ยืนยันค่าดังกล่าวกับ release identity ใน S8-T05

## Explicit non-goals

- ไม่เปลี่ยน `Package.swift`
- ไม่เปลี่ยน Swift runtime behavior หรือ visual hierarchy
- ไม่สร้าง `.app` artifact ใน S8-T03
- ไม่เพิ่ม signing, notarization หรือ Gatekeeper logic ใน S8-T03

## Internal team distribution

- Internal distribution ใช้ fresh `.app` จาก `Packaging/build-app.sh` และ archive จาก `Packaging/internal-release.sh`
- Ad-hoc signing ใช้เพื่อ seal bundle ภายในเครื่องเท่านั้น ไม่ใช่ external distribution signing
- Developer ID certificate, private key, notarization และ Gatekeeper approval อยู่นอกขอบเขต internal team package
