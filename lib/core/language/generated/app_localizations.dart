import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L
/// returned by `L.of(context)`.
///
/// Applications need to include `L.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L.localizationsDelegates,
///   supportedLocales: L.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L.supportedLocales
/// property.
abstract class L {
  L(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L of(BuildContext context) {
    return Localizations.of<L>(context, L)!;
  }

  static const LocalizationsDelegate<L> delegate = _LDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// Ten ung dung
  ///
  /// In vi, this message translates to:
  /// **'Lovy'**
  String get appName;

  /// Nut luu chung
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get commonSave;

  /// Nut dong/hoan tat
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get commonDone;

  /// Nut huy
  ///
  /// In vi, this message translates to:
  /// **'Huỷ'**
  String get commonCancel;

  /// Nut xoa
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get commonDelete;

  /// Nut chia se
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get commonShare;

  /// Nhan tro nang nut quay lai
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get commonBack;

  /// Nhan tro nang nut sua
  ///
  /// In vi, this message translates to:
  /// **'Sửa'**
  String get commonEdit;

  /// So luong anh
  ///
  /// In vi, this message translates to:
  /// **'{count} ảnh'**
  String commonPhotos(int count);

  /// Phu de duoi ten hai nguoi o trang chu
  ///
  /// In vi, this message translates to:
  /// **'đang bên nhau'**
  String get homeTogether;

  /// Nhan the dem ngay o trang chu
  ///
  /// In vi, this message translates to:
  /// **'Ngày bên nhau'**
  String get homeCounterLabel;

  /// Ngay bat dau duoi so ngay ben nhau
  ///
  /// In vi, this message translates to:
  /// **'kể từ {date}'**
  String homeCounterSince(String date);

  /// Huy hieu dem nguoc toi ky niem nam
  ///
  /// In vi, this message translates to:
  /// **'♥ {years} năm — còn {days} ngày'**
  String homeMilestone(int years, int days);

  /// Goi y o nhan tin o trang chu
  ///
  /// In vi, this message translates to:
  /// **'Nhắn cho {name}…'**
  String homeMessageHint(String name);

  /// Xac nhan sau khi gui tin nhan
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi tới {name}'**
  String homeMessageSent(String name);

  /// Xac nhan sau khi gui bieu cam
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi {emoji}'**
  String homeReactionSent(String emoji);

  /// Tuoi va ngay sinh tren the hai nguoi
  ///
  /// In vi, this message translates to:
  /// **'{age} tuổi · {date}'**
  String homeAgeLine(int age, String date);

  /// Nhan tro nang nut chuong
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get homeNotifications;

  /// Thong bao rong
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo mới'**
  String get homeNoNotifications;

  /// Chip nguoi nhan tren man hinh chup anh
  ///
  /// In vi, this message translates to:
  /// **'Gửi tới {name}'**
  String cameraSendTo(String name);

  /// Goi y o ghi chu tren anh
  ///
  /// In vi, this message translates to:
  /// **'Thêm ghi chú…'**
  String get cameraCaptionHint;

  /// Ghi chu mac dinh tren anh
  ///
  /// In vi, this message translates to:
  /// **'Nhớ em 💗'**
  String get cameraDefaultCaption;

  /// Chu thich duoi nut chup
  ///
  /// In vi, this message translates to:
  /// **'Ảnh sẽ hiện ngay trên màn hình của {name}'**
  String cameraHint(String name);

  /// Che do chup anh
  ///
  /// In vi, this message translates to:
  /// **'Ảnh'**
  String get cameraModePhoto;

  /// Che do quay video
  ///
  /// In vi, this message translates to:
  /// **'Video 5s'**
  String get cameraModeVideo;

  /// Nhan tro nang nut flash
  ///
  /// In vi, this message translates to:
  /// **'Đèn flash'**
  String get cameraFlash;

  /// Nhan tro nang nut doi camera
  ///
  /// In vi, this message translates to:
  /// **'Đổi camera'**
  String get cameraFlip;

  /// Nhan tro nang nut mo thu vien
  ///
  /// In vi, this message translates to:
  /// **'Thư viện'**
  String get cameraGallery;

  /// Nhan tro nang nut dong
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get cameraClose;

  /// Xac nhan sau khi gui anh
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi cho {name}'**
  String cameraSent(String name);

  /// Trang thai rong khi chua chon anh
  ///
  /// In vi, this message translates to:
  /// **'Chọn một ảnh để gửi'**
  String get cameraEmpty;

  /// Thong bao khi nguoi dung tu choi quyen camera
  ///
  /// In vi, this message translates to:
  /// **'Lovy chưa được phép dùng camera. Hãy bật quyền camera trong Cài đặt.'**
  String get cameraPermissionDenied;

  /// Thong bao khi camera khong khoi dong duoc
  ///
  /// In vi, this message translates to:
  /// **'Không mở được camera trên thiết bị này'**
  String get cameraUnavailable;

  /// Thong bao khi ong kinh hien tai khong ho tro flash
  ///
  /// In vi, this message translates to:
  /// **'Camera này không có đèn flash'**
  String get cameraFlashUnavailable;

  /// Thong bao khi chup anh bi loi
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh không thành công, thử lại nhé'**
  String get cameraCaptureFailed;

  /// Tieu de buoc chao mung cua onboarding
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng tới Lovy'**
  String get onboardWelcomeTitle;

  /// Mo ta duoi tieu de chao mung
  ///
  /// In vi, this message translates to:
  /// **'Nơi cất giữ từng ngày bên nhau, từng bức ảnh và kỷ niệm của hai bạn.'**
  String get onboardWelcomeBody;

  /// Nut o buoc chao mung
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get onboardStart;

  /// Nut sang buoc tiep theo
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get onboardNext;

  /// Nut ket thuc onboarding
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất'**
  String get onboardFinish;

  /// Tieu de buoc chon ngay bat dau yeu
  ///
  /// In vi, this message translates to:
  /// **'Hai bạn bắt đầu yêu từ ngày nào?'**
  String get onboardSinceTitle;

  /// Mo ta buoc chon ngay bat dau yeu
  ///
  /// In vi, this message translates to:
  /// **'Lovy sẽ đếm từng ngày bên nhau kể từ hôm đó.'**
  String get onboardSinceBody;

  /// Chu tren the chon ngay khi chua chon
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày'**
  String get onboardSincePick;

  /// So ngay ben nhau tinh tu ngay da chon
  ///
  /// In vi, this message translates to:
  /// **'{count} ngày bên nhau'**
  String onboardSinceDays(String count);

  /// Tieu de buoc nhap thong tin hai nguoi
  ///
  /// In vi, this message translates to:
  /// **'Giới thiệu về hai bạn'**
  String get onboardCoupleTitle;

  /// Mo ta buoc nhap thong tin hai nguoi
  ///
  /// In vi, this message translates to:
  /// **'Tên, biệt danh và ngày sinh sẽ hiện trên màn hình chính.'**
  String get onboardCoupleBody;

  /// Tieu de phan thong tin nguoi nam
  ///
  /// In vi, this message translates to:
  /// **'Nam'**
  String get onboardHim;

  /// Tieu de phan thong tin nguoi nu
  ///
  /// In vi, this message translates to:
  /// **'Nữ'**
  String get onboardHer;

  /// Nut them anh dai dien khi chua co anh
  ///
  /// In vi, this message translates to:
  /// **'Thêm ảnh đại diện'**
  String get onboardAddAvatar;

  /// Goi y o ngay sinh khi chua chon
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày sinh'**
  String get onboardBirthdayPick;

  /// Loi khi bo trong ten
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhập tên'**
  String get onboardNameRequired;

  /// Loi khi chua chon ngay sinh
  ///
  /// In vi, this message translates to:
  /// **'Hãy chọn ngày sinh'**
  String get onboardBirthdayRequired;

  /// Loi tong khi thong tin hai nguoi chua du
  ///
  /// In vi, this message translates to:
  /// **'Điền tên và ngày sinh của cả hai để tiếp tục'**
  String get onboardCoupleIncomplete;

  /// Tieu de man hinh ky niem
  ///
  /// In vi, this message translates to:
  /// **'Kỷ niệm'**
  String get memoriesTitle;

  /// So khoanh khac duoi tieu de
  ///
  /// In vi, this message translates to:
  /// **'{count} khoảnh khắc'**
  String memoriesMoments(int count);

  /// Tab luoi anh
  ///
  /// In vi, this message translates to:
  /// **'Lưới ảnh'**
  String get memoriesTabGrid;

  /// Tab lich
  ///
  /// In vi, this message translates to:
  /// **'Lịch'**
  String get memoriesTabCalendar;

  /// Nhan tro nang nut tao ky niem
  ///
  /// In vi, this message translates to:
  /// **'Tạo kỷ niệm'**
  String get memoriesCreate;

  /// Don vi anh tren thanh thong ke
  ///
  /// In vi, this message translates to:
  /// **'ảnh'**
  String get memoriesStatPhotos;

  /// Don vi thang tren thanh thong ke
  ///
  /// In vi, this message translates to:
  /// **'tháng'**
  String get memoriesStatMonths;

  /// Tieu de trang thai rong
  ///
  /// In vi, this message translates to:
  /// **'Chưa có kỷ niệm nào'**
  String get memoriesEmptyTitle;

  /// Mo ta trang thai rong
  ///
  /// In vi, this message translates to:
  /// **'Chụp một tấm ảnh hoặc tạo kỷ niệm đầu tiên của hai người.'**
  String get memoriesEmptyDesc;

  /// Dong tac gia va so anh
  ///
  /// In vi, this message translates to:
  /// **'{names} · {count} ảnh'**
  String memoriesPhotoBy(String names, int count);

  /// Tieu de sheet chon ky niem khi mot ngay co nhieu ky niem
  ///
  /// In vi, this message translates to:
  /// **'Kỷ niệm trong ngày này'**
  String get memoriesDayPick;

  /// Tieu de man hinh chi tiet
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết kỷ niệm'**
  String get memoryDetailTitle;

  /// Tieu de man hinh sua
  ///
  /// In vi, this message translates to:
  /// **'Sửa kỷ niệm'**
  String get memoryEditTitle;

  /// Tieu de man hinh tao moi
  ///
  /// In vi, this message translates to:
  /// **'Kỷ niệm mới'**
  String get memoryCreateTitle;

  /// Nhan o ten ky niem
  ///
  /// In vi, this message translates to:
  /// **'Tên kỷ niệm'**
  String get memoryFieldName;

  /// Nhan o ghi chu
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get memoryFieldNote;

  /// Nhan dong chon ngay
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get memoryFieldDate;

  /// Nhan dong anh da chon
  ///
  /// In vi, this message translates to:
  /// **'Ảnh đã chọn'**
  String get memoryFieldPhotos;

  /// Nut doi anh bia
  ///
  /// In vi, this message translates to:
  /// **'Đổi ảnh bìa'**
  String get memoryChangeCover;

  /// Nut luu ky niem
  ///
  /// In vi, this message translates to:
  /// **'Lưu kỷ niệm'**
  String get memorySave;

  /// Nut xoa ky niem
  ///
  /// In vi, this message translates to:
  /// **'Xóa kỷ niệm'**
  String get memoryDelete;

  /// Tieu de hop thoai xac nhan xoa
  ///
  /// In vi, this message translates to:
  /// **'Xoá kỷ niệm này?'**
  String get memoryDeleteConfirm;

  /// Mo ta hop thoai xac nhan xoa
  ///
  /// In vi, this message translates to:
  /// **'Ảnh và ghi chú của kỷ niệm sẽ bị xoá vĩnh viễn.'**
  String get memoryDeleteConfirmDesc;

  /// Goi y o ghi chu
  ///
  /// In vi, this message translates to:
  /// **'Hôm đó có gì đáng nhớ?'**
  String get memoryNoteHint;

  /// Goi y o ten ky niem
  ///
  /// In vi, this message translates to:
  /// **'Đặt tên cho kỷ niệm'**
  String get memoryNameHint;

  /// Loi khi luu ma chua chon anh
  ///
  /// In vi, this message translates to:
  /// **'Chọn ít nhất một ảnh'**
  String get memoryNeedPhoto;

  /// Nut them anh vao ky niem
  ///
  /// In vi, this message translates to:
  /// **'Thêm ảnh'**
  String get memoryAddPhotos;

  /// Tieu de sheet sua thong tin
  ///
  /// In vi, this message translates to:
  /// **'Sửa thông tin'**
  String get profileSheetTitle;

  /// Phu de sheet sua thong tin
  ///
  /// In vi, this message translates to:
  /// **'Thông tin này hiện trên trang chủ của hai người'**
  String get profileSheetSubtitle;

  /// Nut doi anh dai dien
  ///
  /// In vi, this message translates to:
  /// **'Đổi ảnh đại diện'**
  String get profileChangeAvatar;

  /// Nhan o ten
  ///
  /// In vi, this message translates to:
  /// **'Tên'**
  String get profileFieldName;

  /// Nhan o biet danh
  ///
  /// In vi, this message translates to:
  /// **'Nickname'**
  String get profileFieldNickname;

  /// Nhan dong ngay sinh
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh'**
  String get profileFieldBirthday;

  /// Nhan dong cung hoang dao
  ///
  /// In vi, this message translates to:
  /// **'Cung hoàng đạo'**
  String get profileFieldZodiac;

  /// Nut luu thay doi
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get profileSaveChanges;

  /// Tieu de sheet ngay ben nhau
  ///
  /// In vi, this message translates to:
  /// **'Ngày bên nhau'**
  String get counterSheetTitle;

  /// Phu de sheet ngay ben nhau
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày bắt đầu để app đếm giúp hai người'**
  String get counterSheetSubtitle;

  /// Dong duoi so ngay trong sheet
  ///
  /// In vi, this message translates to:
  /// **'ngày kể từ {date}'**
  String counterDaysSince(String date);

  /// Nhan dong ngay bat dau
  ///
  /// In vi, this message translates to:
  /// **'Ngày bắt đầu'**
  String get counterFieldStart;

  /// Nhan dong nhan hien thi
  ///
  /// In vi, this message translates to:
  /// **'Nhãn hiển thị'**
  String get counterFieldLabel;

  /// Nhan dong nhac ky niem
  ///
  /// In vi, this message translates to:
  /// **'Nhắc kỷ niệm hằng năm'**
  String get counterFieldReminder;

  /// Tieu de sheet cai dat
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settingsTitle;

  /// Nhom cai dat chung
  ///
  /// In vi, this message translates to:
  /// **'Chung'**
  String get settingsGeneral;

  /// Nhom cai dat tai khoan
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get settingsAccount;

  /// Dong doi ngon ngu
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get settingsLanguage;

  /// Mo ta khi dang dung tieng Viet
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng Tiếng Việt'**
  String get settingsLanguageDescVi;

  /// Mo ta khi dang dung tieng Anh
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng Tiếng Anh'**
  String get settingsLanguageDescEn;

  /// Dong bat/tat thong bao
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get settingsNotifications;

  /// Dong cai dat widget
  ///
  /// In vi, this message translates to:
  /// **'Widget màn hình chính'**
  String get settingsWidget;

  /// Mo ta cai dat widget
  ///
  /// In vi, this message translates to:
  /// **'Ghim ảnh mới nhất ra màn hình chính'**
  String get settingsWidgetDesc;

  /// Dong bat/tat giao dien toi
  ///
  /// In vi, this message translates to:
  /// **'Giao diện tối'**
  String get settingsTheme;

  /// Mo ta doi giao dien
  ///
  /// In vi, this message translates to:
  /// **'Đổi giữa nền sáng và nền tối'**
  String get settingsThemeDesc;

  /// Dong dang xuat
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get settingsLogout;

  /// Nhan tro nang nut mo cai dat
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settingsOpen;

  /// Cung hoang dao
  ///
  /// In vi, this message translates to:
  /// **'Cung Bạch Dương'**
  String get zodiacAries;

  /// Cung hoang dao
  ///
  /// In vi, this message translates to:
  /// **'Cung Kim Ngưu'**
  String get zodiacTaurus;

  /// Cung hoang dao
  ///
  /// In vi, this message translates to:
  /// **'Cung Song Tử'**
  String get zodiacGemini;

  /// Cung hoang dao
  ///
  /// In vi, this message translates to:
  /// **'Cung Cự Giải'**
  String get zodiacCancer;

  /// Cung hoang dao
  ///
  /// In vi, this message translates to:
  /// **'Cung Sư Tử'**
  String get zodiacLeo;

  /// Cung hoang dao
  ///
  /// In vi, this message translates to:
  /// **'Cung Xử Nữ'**
  String get zodiacVirgo;

  /// Cung hoang dao
  ///
  /// In vi, this message translates to:
  /// **'Cung Thiên Bình'**
  String get zodiacLibra;

  /// Cung hoang dao
  ///
  /// In vi, this message translates to:
  /// **'Cung Bọ Cạp'**
  String get zodiacScorpio;

  /// Cung hoang dao
  ///
  /// In vi, this message translates to:
  /// **'Cung Nhân Mã'**
  String get zodiacSagittarius;

  /// Cung hoang dao
  ///
  /// In vi, this message translates to:
  /// **'Cung Ma Kết'**
  String get zodiacCapricorn;

  /// Cung hoang dao
  ///
  /// In vi, this message translates to:
  /// **'Cung Bảo Bình'**
  String get zodiacAquarius;

  /// Cung hoang dao
  ///
  /// In vi, this message translates to:
  /// **'Cung Song Ngư'**
  String get zodiacPisces;
}

class _LDelegate extends LocalizationsDelegate<L> {
  const _LDelegate();

  @override
  Future<L> load(Locale locale) {
    return SynchronousFuture<L>(lookupL(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_LDelegate old) => false;
}

L lookupL(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return LEn();
    case 'vi':
      return LVi();
  }

  throw FlutterError(
    'L.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
