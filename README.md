# QUIZORA: Brain Challenge V1.0
Think Fast. Learn More. (Flutter, Dart, Material 3, Dark Modern)

## Build APK (GitHub Actions)
1. Push folder ini ke repo GitHub (branch `main`).
2. Tab Actions > "Build APK" > tunggu selesai.
3. Unduh artifact `quizora-release-apk` (app-release.apk).

Folder `android/` dibuat otomatis oleh workflow dari template Flutter stable, lalu dipatch:
minSdk 26 (Android 8.0), izin INTERNET, nama app, ikon. Target SDK mengikuti default Flutter stable
(naikkan ke API 37 kalau toolchain-nya sudah mendukung).

## Update konten (opsional, butuh internet)
Ubah `kUpdateUrl` di `lib/store.dart` ke URL JSON milikmu:
```json
{
  "questions": [{"c":"gk","d":0,"q":"Teks id|Text en","o":["benar","salah1","salah2","salah3"]}],
  "lessons": [{"id":"a1","c":"sci","t":"Judul|Title","s":"Ringkasan|Summary","b":"Isi|Body","f":[["Tanya|Question","Jawab|Answer"]]}]
}
```
`c` = gk | his | sci | tech | phy, `d` = 0 Easy, 1 Medium, 2 Hard, `o[0]` = jawaban benar.
