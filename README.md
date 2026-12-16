# Lovy

Ứng dụng lưu giữ kỷ niệm dành cho các cặp đôi — đếm ngày bên nhau, gửi ảnh
cho nhau, và gom mọi khoảnh khắc vào một nơi.


**Flutter** · **Riverpod** · **GoRouter** · hỗ trợ Tiếng Việt & English ·
giao diện sáng và tối.

---

## Màn hình

| Màn hình | Nội dung |
|---|---|
| **Trang chủ** | Thẻ đếm "ngày bên nhau" + carousel kỷ niệm (hiệu ứng coverflow 3D), thẻ thông tin hai người với trái tim đập, ô nhắn tin kèm biểu cảm nhanh |
| **Chụp ảnh** | Khung vuông xem trước, ghi chú trên ảnh, nút chụp, đổi camera, chọn từ thư viện, chế độ Ảnh / Video |
| **Kỷ niệm** | Tab **Lưới ảnh** (thanh thống kê + lưới 3 cột) và tab **Lịch** (ảnh bìa theo từng ngày trong tháng) |
| **Chi tiết kỷ niệm** | Ảnh bìa, tiêu đề, ghi chú, avatar cặp đôi, thư viện ảnh, chia sẻ / xoá |
| **Tạo · Sửa kỷ niệm** | Đổi ảnh bìa, tên, ngày, ghi chú, chọn ảnh (chạm để đặt làm bìa, giữ để bỏ) |

Ba bottom sheet: **Sửa thông tin**, **Ngày bên nhau**, **Cài đặt**
(ngôn ngữ VI/EN, giao diện tối, thông báo, widget, đăng xuất).

---

## Chạy dự án

Dự án ghim **Flutter 3.44.0** qua fvm (`.fvmrc`) — luôn dùng `fvm flutter`
thay cho `flutter` để chạy đúng phiên bản SDK.

```bash
fvm flutter pub get
fvm flutter gen-l10n      # sinh lại file localization từ ARB
fvm flutter run
```

Build:

```bash
fvm flutter build apk --release
fvm flutter build ios --release
fvm flutter build web --release
```

---

## Cấu trúc

```
lib/
├── main.dart                     # khởi tạo SharedPreferences + ProviderScope
├── app.dart                      # MaterialApp.router, theme, locale, ScreenUtil
├── core/
│   ├── router/app_router.dart    # GoRouter: ShellRoute (3 tab) + route kỷ niệm
│   ├── theme/
│   │   ├── lovy_colors.dart      # ThemeExtension: token màu sáng/tối
│   │   ├── lovy_tokens.dart      # radius, spacing, typography, motion
│   │   └── lovy_theme.dart       # dựng ThemeData từ token
│   ├── extensions/l10n_extension.dart
│   └── utils/                    # định dạng ngày/số, cung hoàng đạo
├── data/
│   ├── models/                   # Couple, Partner, Memory
│   └── repositories/             # đọc/ghi SharedPreferences + dữ liệu mẫu
├── features/
│   ├── home/                     # trang chủ + widget riêng
│   ├── camera/                   # màn hình chụp ảnh
│   ├── memories/                 # lưới ảnh & lịch
│   ├── memory/                   # chi tiết, tạo, sửa
│   ├── settings/                 # 3 bottom sheet
│   └── shell/                    # tab bar nổi + provider chung
├── shared/widgets/
│   ├── ds/                       # design system (port từ Locket)
│   └── lovy_image.dart           # ảnh từ asset hoặc file trên máy
└── l10n/                         # app_vi.arb (gốc), app_en.arb
```

---

## Design system

`lib/shared/widgets/ds/` là bản port Flutter của các component Locket dùng
trong bản thiết kế. Mỗi widget bám sát CSS gốc (`_ds_bundle.css`):

`LovyButton` · `LovyIconButton` · `LovyChip` · `LovyToggle` · `LovyAvatar` ·
`LovyCard` · `LovyListSection` / `LovyListRow` · `LovyTextField` ·
`LovyStatBar` · `LovyTabBar` · `LovyShutterButton` · `LovyMessageBar` ·
`LovyPhotoGrid` · `LovyCalendarCard` · `LovyBottomSheet` · `LovyEmptyState` ·
`LovyCoverflow` / `LovyDots`

### Token

Màu lấy qua `context.c` (`LovyColors` — một `ThemeExtension`), đổi theo
giao diện sáng/tối:

```dart
final c = context.c;
c.accent        // #FF5C8A
c.bg            // #FFF6F9 sáng · #0E0709 tối
c.surface1       // …surface4, hairline, scrim
c.textPrimary    // …textSecondary, textTertiary
c.shadowFloat    // glowAccent, shadowSheet
```

Khoảng cách, bo góc, kiểu chữ và chuyển động lấy từ `LovySpace`,
`LovyRadius`, `LovyType`, `LovyMotion`. Mọi kích thước dùng đơn vị
responsive của `flutter_screenutil` (`.w`, `.h`, `.sp`, `.r`) trên khung
thiết kế gốc **390×844**.

---

## State

Toàn bộ state dùng **Riverpod**:

| Provider | Vai trò |
|---|---|
| `sharedPreferencesProvider` | ghi đè trong `main()` |
| `themeModeProvider` | sáng / tối, có lưu lại |
| `localeProvider` | `vi` (mặc định) / `en`, có lưu lại |
| `notificationsProvider` | công tắc thông báo |
| `sheetOpenProvider` | ẩn tab bar khi bottom sheet mở |
| `coupleProvider` | hồ sơ hai người + ngày bắt đầu |
| `memoriesProvider` | danh sách kỷ niệm (thêm/sửa/xoá) |
| `allPhotosProvider` | mọi ảnh, phục vụ lưới và thư viện |
| `memoriesTabProvider` | tab lưới ảnh / lịch |

Dữ liệu lưu bằng `SharedPreferences` dưới dạng JSON; lần chạy đầu app tự
nạp bộ dữ liệu mẫu khớp với bản thiết kế.

---

## Localization

Chuỗi hiển thị lấy qua `context.l10n`, **không** viết thẳng trong widget.
Thêm khoá mới vào **cả hai** file `lib/l10n/app_vi.arb` và
`lib/l10n/app_en.arb` (kèm mô tả `@key`), rồi chạy `fvm flutter gen-l10n`.

---

## Ảnh mẫu

`assets/images/demo/` là ảnh dựng sẵn từ giai đoạn thiết kế; app không
còn seed dữ liệu từ đây — couple và kỷ niệm lấy từ Lovy API
(`D:\lovy-backend`).

## Môi trường API

Chọn bằng `--dart-define=APP_ENV=dev|prod`. Nếu không truyền, bản release
dùng `prod`, còn debug/profile dùng `dev` (API local, cổng 4000). Trỏ tới
server khác bằng `--dart-define=API_BASE_URL=https://.../api/v1`.
