# Hướng dẫn cấu hình & publish Lovy lên Google Play Store

Tài liệu này hướng dẫn từng bước: cấu hình ký app (signing), build bản release, đưa app lên Google Play Console và cập nhật các phiên bản sau.

| Thông tin | Giá trị |
|---|---|
| Tên app | Lovy |
| Package name (applicationId) | `com.justcode.lovy` |
| Flutter | 3.44.0 (qua `fvm`, xem `.fvmrc`) |
| Định dạng upload | Android App Bundle (`.aab`) |

> Tất cả lệnh bên dưới chạy từ thư mục gốc của project (`lovy/`), trừ khi ghi khác.

---

## Mục lục

1. [Tổng quan về signing](#1-tổng-quan-về-signing)
2. [Tạo upload keystore](#2-tạo-upload-keystore)
3. [Cấu hình `key.properties`](#3-cấu-hình-keyproperties)
4. [Cấu hình Gradle](#4-cấu-hình-gradle)
5. [Bảo mật keystore](#5-bảo-mật-keystore)
6. [Chuẩn bị app trước khi build](#6-chuẩn-bị-app-trước-khi-build)
7. [Build file AAB](#7-build-file-aab)
8. [Tạo tài khoản Google Play Console](#8-tạo-tài-khoản-google-play-console)
9. [Tạo app trên Play Console](#9-tạo-app-trên-play-console)
10. [Hoàn thành "Set up your app"](#10-hoàn-thành-set-up-your-app)
11. [Store listing](#11-store-listing)
12. [Upload bản build & testing](#12-upload-bản-build--testing)
13. [Lên Production](#13-lên-production)
14. [Việc cần làm sau khi publish](#14-việc-cần-làm-sau-khi-publish)
15. [Phát hành bản cập nhật](#15-phát-hành-bản-cập-nhật)
16. [Tự động hoá (Fastlane / GitHub Actions)](#16-tự-động-hoá-fastlane--github-actions)
17. [Xử lý lỗi thường gặp](#17-xử-lý-lỗi-thường-gặp)
18. [Checklist trước khi submit](#18-checklist-trước-khi-submit)

---

## 1. Tổng quan về signing

Google Play dùng 2 loại key:

| Key | Ai giữ | Vai trò |
|---|---|---|
| **App signing key** | Google (Play App Signing) | Ký file APK cuối cùng cài trên máy người dùng |
| **Upload key** | Team mình (`upload-keystore.jks`) | Ký file `.aab` trước khi upload lên Play Console |

Khi bật **Play App Signing** (mặc định với app mới), Google giữ app signing key. Nếu mất upload key, có thể yêu cầu Google reset — nhưng quy trình mất vài ngày, nên **vẫn phải backup cẩn thận**.

---

## 2. Tạo upload keystore

> Lovy đã có sẵn `android/upload-keystore.jks`. Chỉ làm bước này nếu cần tạo keystore mới (ví dụ project khác).

```bash
keytool -genkey -v \
  -keystore android/upload-keystore.jks \
  -storetype JKS \
  -keyalg RSA -keysize 2048 \
  -validity 10000 \
  -alias upload
```

- `keytool` đi kèm JDK (ví dụ `C:\Program Files\Eclipse Adoptium\jdk-21...\bin\keytool.exe`). Nếu không có trong PATH, chạy bằng đường dẫn đầy đủ.
- Lệnh sẽ hỏi mật khẩu keystore, mật khẩu key, và thông tin tổ chức (CN, O, C…).
- `-validity 10000` ≈ 27 năm. Google yêu cầu key còn hạn tới sau 22/10/2033.

**Xem lại thông tin keystore** (alias, SHA-1, SHA-256, hạn dùng):

```bash
keytool -list -v -keystore android/upload-keystore.jks
```

Ghi lại **alias** — cần dùng ở bước tiếp theo.

---

## 3. Cấu hình `key.properties`

Tạo file `android/key.properties`:

```properties
storePassword=<mật khẩu keystore>
keyPassword=<mật khẩu key>
keyAlias=upload
storeFile=../upload-keystore.jks
```

| Trường | Ý nghĩa |
|---|---|
| `storePassword` | Mật khẩu của file `.jks` |
| `keyPassword` | Mật khẩu của key bên trong (thường trùng `storePassword` với keystore PKCS12) |
| `keyAlias` | Alias khi tạo key (kiểm tra bằng `keytool -list`) |
| `storeFile` | Đường dẫn tới `.jks`, **tính từ thư mục `android/app/`** |

Vì keystore nằm ở `android/upload-keystore.jks`, nên `storeFile=../upload-keystore.jks`.

---

## 4. Cấu hình Gradle

File `android/app/build.gradle.kts` đã được cấu hình đọc `key.properties`:

```kotlin
import java.io.FileInputStream
import java.util.Properties

plugins { /* ... */ }

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    // ...
    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}
```

- Có `key.properties` → bản release được ký bằng upload key.
- Không có `key.properties` (máy dev khác) → fallback về debug key để `flutter run --release` vẫn chạy được. Google Play **từ chối** bản ký bằng debug key, nên không lo upload nhầm.
- **Không bao giờ** hardcode mật khẩu trong `build.gradle.kts`.

---

## 5. Bảo mật keystore

`android/.gitignore` phải có:

```gitignore
key.properties
**/*.keystore
**/*.jks
```

Kiểm tra file đã bị ignore:

```bash
git check-ignore -v android/upload-keystore.jks android/key.properties
```

**Backup bắt buộc:**

- Lưu `upload-keystore.jks` + mật khẩu + alias vào password manager (1Password, Bitwarden…) hoặc drive nội bộ có phân quyền.
- Không gửi keystore qua chat/email.
- Nếu keystore từng bị commit lên git, coi như đã lộ → tạo key mới và (nếu app đã lên Play) yêu cầu Google reset upload key.

---

## 6. Chuẩn bị app trước khi build

### 6.1. Version

Trong `pubspec.yaml`:

```yaml
version: 1.0.0+1
#        │     └─ versionCode (số nguyên, PHẢI tăng mỗi lần upload)
#        └─────── versionName (hiển thị cho người dùng)
```

### 6.2. Permissions

Google Play review rất kỹ các quyền nhạy cảm. Chỉ khai báo quyền app thực sự dùng trong `android/app/src/main/AndroidManifest.xml`.

| Quyền | Ghi chú |
|---|---|
| `CAMERA`, `INTERNET`, `ACCESS_NETWORK_STATE` | Cần cho Lovy — giữ lại |
| `RECORD_AUDIO` | Chỉ giữ nếu quay video có tiếng |
| `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` | Phải khai báo lý do trong Play Console. Bỏ nếu không dùng |
| `READ_MEDIA_IMAGES` / `READ_MEDIA_VIDEO` | Theo chính sách *Photo & Video Permissions*, app không cần truy cập toàn bộ thư viện phải dùng **Photo Picker**. `image_picker` đã dùng Photo Picker → nên bỏ |
| `READ_EXTERNAL_STORAGE` / `WRITE_EXTERNAL_STORAGE` | Không còn hiệu lực từ Android 13. Nếu cần cho máy cũ, thêm `android:maxSdkVersion="32"` |
| `CALL_PHONE`, `USE_SIP`, `RECORD_VIDEO`, `MODIFY_AUDIO_SETTINGS` | Bỏ nếu không dùng |

### 6.3. Thông tin app

- Tên hiển thị: `android:label` trong `AndroidManifest.xml`.
- Icon: đã sinh bởi `flutter_launcher_icons` (thư mục `mipmap-*`).
- `targetSdk` lấy từ Flutter (`flutter.targetSdkVersion`). Google Play yêu cầu app mới phải target API level gần nhất (tăng hằng năm vào tháng 8 — xem [Target API level requirements](https://support.google.com/googleplay/android-developer/answer/11926878)). Nếu Play Console báo lỗi target API, nâng Flutter hoặc đặt `targetSdk` thủ công.

### 6.4. Test bản release trên máy thật

```bash
fvm flutter run --release
```

Kiểm tra kỹ các tính năng dùng reflection/plugin native (Firebase, camera, face detection) vì R8 (`isMinifyEnabled = true`) có thể xoá nhầm class. Nếu crash, bổ sung rule vào `android/app/proguard-rules.pro`.

---

## 7. Build file AAB

```bash
fvm flutter clean
fvm flutter pub get
fvm flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

**Xác minh file đã ký đúng upload key:**

```bash
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
```

So sánh SHA-256 với kết quả `keytool -list -v -keystore android/upload-keystore.jks`. Nếu thấy `CN=Android Debug` → `key.properties` chưa được đọc (sai đường dẫn hoặc thiếu file).

**(Tuỳ chọn) Tách debug symbols** để giảm kích thước và vẫn đọc được stack trace:

```bash
fvm flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

Giữ lại thư mục `build/symbols` cho mỗi version để giải mã crash.

---

## 8. Tạo tài khoản Google Play Console

1. Truy cập <https://play.google.com/console> → đăng ký Developer account.
2. Phí đăng ký: **25 USD** (một lần).
3. Chọn loại tài khoản:

| Loại | Yêu cầu | Lưu ý |
|---|---|---|
| **Cá nhân** | Xác minh CCCD/hộ chiếu | Tài khoản tạo sau 13/11/2023 **bắt buộc chạy Closed testing với ≥ 12 tester trong ≥ 14 ngày liên tục** trước khi được lên Production |
| **Tổ chức** | Số **D-U-N-S** của công ty, website, email/SĐT doanh nghiệp | Không bị yêu cầu 12 tester/14 ngày. Nên dùng cho app công ty |

4. Hoàn tất xác minh danh tính và số điện thoại (có thể mất vài ngày).

---

## 9. Tạo app trên Play Console

**All apps → Create app**:

| Trường | Giá trị |
|---|---|
| App name | Lovy |
| Default language | Tiếng Việt – vi-VN |
| App or game | App |
| Free or paid | Free (không thể đổi từ Free sang Paid sau này) |
| Declarations | Tick đồng ý Developer Program Policies & US export laws |

---

## 10. Hoàn thành "Set up your app"

Vào **Dashboard → Set up your app**, hoàn thành tất cả mục:

### 10.1. Privacy policy
- **Bắt buộc** (app dùng camera và lưu dữ liệu người dùng).
- Cần một URL công khai (có thể host trên website/landing page của Lovy).
- Nội dung tối thiểu: dữ liệu thu thập, mục đích, chia sẻ với bên thứ ba (Firebase), cách xoá tài khoản/dữ liệu, liên hệ.

### 10.2. App access
- Nếu app yêu cầu đăng nhập → chọn *All or some functionality is restricted* và cung cấp **tài khoản test** (username/password + hướng dẫn) cho đội review của Google.

### 10.3. Ads
- Khai báo app có hiển thị quảng cáo hay không.

### 10.4. Content rating
- Điền bảng câu hỏi IARC (bạo lực, nội dung người dùng tạo, chia sẻ vị trí…).
- Lovy cho phép người dùng chia sẻ ảnh → trả lời đúng phần *user-generated content / users can interact*.

### 10.5. Target audience and content
- Chọn **18+** (app dành cho cặp đôi) để tránh bị áp chính sách *Families* dành cho trẻ em.

### 10.6. Data safety
Khai báo chi tiết dữ liệu thu thập/chia sẻ. Với Lovy, tối thiểu cần xem xét:

| Loại dữ liệu | Thu thập? | Mục đích |
|---|---|---|
| Photos and videos | Có | App functionality |
| Personal info (tên, email…) | Có nếu có tài khoản | Account management |
| Crash logs, diagnostics | Có (Firebase Crashlytics) | Analytics / App functionality |
| Device or other IDs | Có (Firebase) | Analytics |
| Location | Chỉ nếu thực sự dùng | — |

Thêm:
- Dữ liệu được **mã hoá khi truyền** (HTTPS) → Yes.
- Người dùng có thể **yêu cầu xoá dữ liệu** → cần có cơ chế + URL hướng dẫn xoá tài khoản (Google bắt buộc với app có tạo tài khoản).

### 10.7. Các mục khác
- **Government apps**: No
- **Financial features**: None
- **Health apps**: No
- **News apps**: No

### 10.8. Khai báo quyền nhạy cảm (nếu có)
Nếu vẫn giữ quyền location, `READ_MEDIA_IMAGES`… Play Console sẽ yêu cầu điền form giải thích + video demo. Đây là lý do nên bỏ các quyền không dùng ở [mục 6.2](#62-permissions).

---

## 11. Store listing

**Grow users → Store presence → Main store listing**:

| Tài nguyên | Yêu cầu |
|---|---|
| App name | ≤ 30 ký tự |
| Short description | ≤ 80 ký tự |
| Full description | ≤ 4000 ký tự |
| App icon | 512 × 512 px, PNG 32-bit, ≤ 1 MB |
| Feature graphic | 1024 × 500 px, JPG hoặc PNG 24-bit (không alpha) |
| Phone screenshots | 2–8 ảnh, cạnh ngắn ≥ 320 px, cạnh dài ≤ 3840 px, tỉ lệ ≤ 2:1 |
| Tablet screenshots | Không bắt buộc (khuyến nghị nếu hỗ trợ tablet) |
| Contact email | Bắt buộc |

**Lưu ý chính sách metadata:** không nhồi từ khoá, không dùng "#1", "best", không đặt giá/khuyến mãi trong tên hoặc icon.

Có thể thêm bản dịch tiếng Anh ở **Manage translations**.

---

## 12. Upload bản build & testing

### 12.1. Các track

| Track | Mục đích | Review |
|---|---|---|
| Internal testing | Tối đa 100 tester, có ngay | Không cần review đầy đủ |
| Closed testing | Nhóm tester theo email/Google Group | Có review |
| Open testing | Ai cũng tham gia được | Có review |
| Production | Công khai | Có review |

### 12.2. Upload bản đầu tiên

1. **Testing → Internal testing** (để test nhanh) hoặc **Closed testing** (nếu tài khoản cá nhân cần đủ 12 tester/14 ngày).
2. **Create new release**.
3. Lần đầu sẽ hỏi **Play App Signing** → chọn *Use Google-generated key* (khuyến nghị).
4. Upload `app-release.aab`.
5. Release name: tự điền theo versionName (ví dụ `1.0.0 (1)`).
6. Release notes (tiếng Việt):
   ```
   <vi-VN>
   Phiên bản đầu tiên của Lovy.
   </vi-VN>
   ```
7. **Next → Save → Send for review** (với Closed testing).

### 12.3. Thêm tester
- **Testers** tab → tạo email list hoặc dùng Google Group.
- Copy **opt-in link** gửi cho tester. Tester phải bấm *Become a tester* rồi tải app từ Play Store.

### 12.4. Yêu cầu 12 tester / 14 ngày (tài khoản cá nhân)
- Cần **≥ 12 tester đã opt-in và giữ app cài đặt** liên tục **≥ 14 ngày**.
- Tester nên thực sự dùng app; Google sẽ hỏi về quá trình test khi apply production.
- Đếm ngày bắt đầu từ khi có đủ 12 tester opt-in.

---

## 13. Lên Production

1. Tài khoản cá nhân: **Dashboard → Apply for production** sau khi đủ điều kiện ở mục 12.4, trả lời bảng câu hỏi về quá trình test.
2. **Production → Create new release** → có thể *Promote release* từ track testing thay vì upload lại.
3. **Countries/regions**: chọn quốc gia phát hành (ví dụ Việt Nam, hoặc tất cả).
4. **Staged rollout** (khuyến nghị): bắt đầu 10–20%, theo dõi crash trên Firebase Crashlytics rồi tăng dần lên 100%.
5. **Send for review**.

Thời gian review lần đầu: vài ngày đến 1–2 tuần. Có thể bật **Managed publishing** để tự chọn thời điểm phát hành sau khi được duyệt.

---

## 14. Việc cần làm sau khi publish

### 14.1. Thêm SHA vào Firebase (quan trọng)

App cài từ Play Store được ký bằng **app signing key của Google**, không phải upload key. Các dịch vụ cần SHA (Google Sign-In, Phone Auth, App Check, Dynamic Links…) sẽ lỗi nếu chưa thêm.

1. Play Console → **Test and release → Setup → App signing** (hoặc *App integrity → App signing*).
2. Copy **SHA-1** và **SHA-256** của cả:
   - *App signing key certificate*
   - *Upload key certificate*
3. Firebase Console → **Project settings → Your apps → com.justcode.lovy → Add fingerprint**.
4. Tải lại `google-services.json` nếu cần và thay vào `android/app/google-services.json`.

### 14.2. Theo dõi
- **Android vitals**: ANR rate, crash rate (Google hạ thứ hạng app nếu vượt ngưỡng).
- **Firebase Crashlytics**: crash theo version.
- **Ratings & reviews**: phản hồi đánh giá của người dùng.

---

## 15. Phát hành bản cập nhật

1. Tăng version trong `pubspec.yaml`:
   ```yaml
   version: 1.0.1+2   # versionCode PHẢI lớn hơn bản trước
   ```
2. Build:
   ```bash
   fvm flutter build appbundle --release
   ```
3. Play Console → track tương ứng → **Create new release** → upload `.aab` → release notes → review → rollout.

Quy ước version gợi ý:

| Thay đổi | Ví dụ |
|---|---|
| Sửa lỗi | `1.0.0+1` → `1.0.1+2` |
| Tính năng mới | `1.0.1+2` → `1.1.0+3` |
| Thay đổi lớn | `1.1.0+3` → `2.0.0+4` |

---

## 16. Tự động hoá (Fastlane / GitHub Actions)

> Chỉ dùng được **sau khi** đã upload thủ công ít nhất một bản lên Play Console.

### 16.1. Tạo service account cho Play Console

1. Google Cloud Console → tạo **Service Account** trong project gắn với Play Console → tạo key JSON.
2. Bật **Google Play Android Developer API**.
3. Play Console → **Users and permissions → Invite new users** → nhập email service account → cấp quyền *Release apps to testing tracks* / *Release to production*.
4. Lưu JSON vào `android/fastlane/play-store-key.json` (**thêm vào `.gitignore`**).

### 16.2. Cấu hình Fastlane

`android/fastlane/Appfile`:

```ruby
json_key_file("fastlane/play-store-key.json")
package_name("com.justcode.lovy")
```

`android/fastlane/Fastfile` — thêm lane:

```ruby
desc "Upload lên Internal testing"
lane :internal do
  sh "cd ../.. && fvm flutter build appbundle --release"
  upload_to_play_store(
    track: "internal",
    aab: "../build/app/outputs/bundle/release/app-release.aab",
    skip_upload_metadata: true,
    skip_upload_images: true,
    skip_upload_screenshots: true
  )
end

desc "Promote Internal → Production (rollout 20%)"
lane :promote_production do
  upload_to_play_store(
    track: "internal",
    track_promote_to: "production",
    rollout: "0.2",
    skip_upload_aab: true,
    skip_upload_metadata: true,
    skip_upload_images: true,
    skip_upload_screenshots: true
  )
end
```

Chạy:

```bash
cd android
bundle exec fastlane internal
```

### 16.3. GitHub Actions

Workflow `.github/workflows/distribute.yml` đã có sẵn (đang comment) phần decode keystore. Cần tạo các GitHub Secrets:

| Secret | Giá trị |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | `base64 -w 0 android/upload-keystore.jks` |
| `KEYSTORE_PASSWORD` | Mật khẩu keystore |
| `KEY_PASSWORD` | Mật khẩu key |
| `KEY_ALIAS` | Alias (ví dụ `upload`) |
| `PLAY_STORE_SERVICE_ACCOUNT` | Nội dung JSON service account |

Khi bật lại workflow, đảm bảo `storeFile` trong `key.properties` khớp với vị trí file `.jks` được decode. Ví dụ workflow hiện decode vào `android/app/keystore.jks` → `storeFile=keystore.jks` (tính từ `android/app/`).

Trên Windows, tạo base64 bằng PowerShell:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("android\upload-keystore.jks")) | Set-Clipboard
```

---

## 17. Xử lý lỗi thường gặp

| Lỗi | Nguyên nhân / Cách xử lý |
|---|---|
| *You uploaded an APK or Android App Bundle that was signed in debug mode* | `key.properties` không tồn tại hoặc sai đường dẫn → kiểm tra mục 3, 4 |
| *Keystore was tampered with, or password was incorrect* | Sai `storePassword` |
| *Cannot recover key* | Sai `keyPassword` |
| *No key with alias 'xxx' found* | Sai `keyAlias` → kiểm tra bằng `keytool -list -v` |
| *Version code 1 has already been used* | Tăng số sau dấu `+` trong `pubspec.yaml` |
| *Your App Bundle is signed with the wrong key* | Upload bằng keystore khác với lần đầu → dùng đúng `upload-keystore.jks`, hoặc yêu cầu reset upload key ở *App signing* |
| App crash chỉ ở bản release | R8 xoá class → thêm rule vào `proguard-rules.pro`, hoặc tạm tắt `isMinifyEnabled` để xác định |
| Google Sign-In lỗi `ApiException: 10` ở bản tải từ Play | Chưa thêm SHA của app signing key vào Firebase → mục 14.1 |
| Bị từ chối vì *Photo and Video Permissions* | Bỏ `READ_MEDIA_IMAGES`/`READ_MEDIA_VIDEO`, dùng Photo Picker |
| Bị từ chối vì *Data safety* không khớp | Khai báo lại Data safety đúng với SDK đang dùng (Firebase, Crashlytics…) |
| Bị từ chối vì thiếu tài khoản test | Điền đầy đủ *App access* (mục 10.2) |

---

## 18. Checklist trước khi submit

**Cấu hình & build**
- [ ] `android/key.properties` đầy đủ, đúng alias/mật khẩu
- [ ] `upload-keystore.jks` + mật khẩu đã backup an toàn
- [ ] Keystore và `key.properties` **không** bị commit (`git check-ignore`)
- [ ] Đã tăng `version` trong `pubspec.yaml`
- [ ] Đã bỏ các permission không dùng
- [ ] Đã test `fvm flutter run --release` trên máy thật
- [ ] Build `.aab` thành công, `keytool -printcert` không phải debug key

**Play Console**
- [ ] Privacy policy URL
- [ ] App access (tài khoản test nếu cần đăng nhập)
- [ ] Ads
- [ ] Content rating
- [ ] Target audience (18+)
- [ ] Data safety
- [ ] Store listing: icon 512, feature graphic 1024×500, ≥ 2 screenshot, mô tả
- [ ] Contact email
- [ ] Đủ 12 tester / 14 ngày (nếu tài khoản cá nhân)

**Sau khi publish**
- [ ] Thêm SHA-1/SHA-256 của app signing key vào Firebase
- [ ] Theo dõi Crashlytics & Android vitals trong staged rollout
