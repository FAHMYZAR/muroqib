# Build & Signing APK Release Muroqib

## 1. Siapkan keystore

Jalankan dari akar repo (butuh `keytool` dari JDK):

```bash
keytool -genkeypair -v \
  -keystore android/app/muroqib-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias muroqib
```

Simpan keystore dan password di tempat aman. Keystore yang hilang berarti
APK baru tidak bisa memperbarui aplikasi yang sudah terpasang.

## 2. Isi `android/key.properties`

```bash
cp android/key.properties.example android/key.properties
```

```properties
storePassword=PASSWORD_ANDA
keyPassword=PASSWORD_ANDA
keyAlias=muroqib
storeFile=muroqib-release.jks
```

`storeFile` relatif terhadap `android/app/`.

## 3. Build

```bash
source .envrc
flutter build apk --release
```

Hasil: `build/app/outputs/flutter-apk/app-release.apk`

Tanpa `android/key.properties`, build release tetap jalan tetapi memakai
kunci debug, jadi tidak cocok untuk dibagikan.

## Catatan

- `android/key.properties`, `*.jks`, dan `*.keystore` sudah masuk `.gitignore`.
  Jangan pernah di-commit.
- `compileSdk = 37` di `android/app/build.gradle.kts` dibutuhkan oleh
  `permission_handler_android` 14.x.
- Cek tanda tangan APK:

  ```bash
  $ANDROID_HOME/build-tools/<versi>/apksigner verify --print-certs \
    build/app/outputs/flutter-apk/app-release.apk
  ```
