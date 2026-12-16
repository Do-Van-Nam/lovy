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

  /// Nut thu lai sau loi
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get commonRetry;

  /// Loi chung
  ///
  /// In vi, this message translates to:
  /// **'Có lỗi xảy ra, thử lại sau nhé.'**
  String get errorGeneric;

  /// Loi mang
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được máy chủ. Kiểm tra mạng rồi thử lại nhé.'**
  String get errorNetwork;

  /// Phien dang nhap het han
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập đã hết hạn, đăng nhập lại nhé.'**
  String get errorSessionExpired;

  /// Bi gioi han tan suat
  ///
  /// In vi, this message translates to:
  /// **'Bạn thao tác hơi nhanh, đợi một chút rồi thử lại nhé.'**
  String get errorRateLimited;

  /// Anh vuot dung luong
  ///
  /// In vi, this message translates to:
  /// **'Ảnh quá lớn (tối đa 15 MB).'**
  String get errorPhotoTooLarge;

  /// Du lieu khong hop le
  ///
  /// In vi, this message translates to:
  /// **'Thông tin chưa hợp lệ, kiểm tra lại nhé.'**
  String get errorInvalidInput;

  /// Tieu de man dang nhap
  ///
  /// In vi, this message translates to:
  /// **'Lưu giữ từng ngày bên nhau'**
  String get authTitle;

  /// Phu de man dang nhap
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để cùng người ấy lưu kỷ niệm trên mọi thiết bị.'**
  String get authSubtitle;

  /// Nut dang nhap Google
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục với Google'**
  String get authWithGoogle;

  /// Nut dang nhap Facebook
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục với Facebook'**
  String get authWithFacebook;

  /// Nut dang nhap bang email
  ///
  /// In vi, this message translates to:
  /// **'Dùng email'**
  String get authWithEmail;

  /// Tieu de sheet dang nhap email
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get authEmailSignInTitle;

  /// Tieu de sheet dang ky email
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản'**
  String get authEmailSignUpTitle;

  /// Nhan o email
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get authFieldEmail;

  /// Goi y o email
  ///
  /// In vi, this message translates to:
  /// **'ban@email.com'**
  String get authFieldEmailHint;

  /// Nhan o mat khau
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get authFieldPassword;

  /// Nut dang nhap
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get authSignIn;

  /// Nut dang ky
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký'**
  String get authSignUp;

  /// Link quen mat khau
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu?'**
  String get authForgotPassword;

  /// Link chuyen sang dang ky
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản? Đăng ký'**
  String get authNoAccount;

  /// Link chuyen sang dang nhap
  ///
  /// In vi, this message translates to:
  /// **'Đã có tài khoản? Đăng nhập'**
  String get authHaveAccount;

  /// Tieu de quen mat khau
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại mật khẩu'**
  String get authResetTitle;

  /// Phu de quen mat khau
  ///
  /// In vi, this message translates to:
  /// **'Nhập email, Lovy sẽ gửi link đặt lại mật khẩu.'**
  String get authResetSubtitle;

  /// Nut gui link dat lai
  ///
  /// In vi, this message translates to:
  /// **'Gửi link'**
  String get authResetSend;

  /// Thong bao da gui link dat lai
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi link đặt lại mật khẩu tới {email}.'**
  String authResetSent(String email);

  /// Tieu de xac minh email
  ///
  /// In vi, this message translates to:
  /// **'Xác minh email'**
  String get authVerifyTitle;

  /// Phu de xac minh email
  ///
  /// In vi, this message translates to:
  /// **'Lovy đã gửi link xác minh tới {email}. Mở link rồi quay lại đây nhé.'**
  String authVerifySubtitle(String email);

  /// Nut da xac minh
  ///
  /// In vi, this message translates to:
  /// **'Mình đã xác minh'**
  String get authVerifyDone;

  /// Nut gui lai email xac minh
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại email'**
  String get authVerifyResend;

  /// Thong bao da gui lai
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi lại email xác minh.'**
  String get authVerifyResent;

  /// Loi email chua xac minh
  ///
  /// In vi, this message translates to:
  /// **'Email chưa được xác minh. Mở link trong hộp thư rồi thử lại nhé.'**
  String get authEmailNotVerified;

  /// Sai thong tin dang nhap
  ///
  /// In vi, this message translates to:
  /// **'Email hoặc mật khẩu không đúng.'**
  String get authErrorWrongCredentials;

  /// Email sai dinh dang
  ///
  /// In vi, this message translates to:
  /// **'Email chưa đúng định dạng.'**
  String get authErrorInvalidEmail;

  /// Thieu mat khau
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu nhé.'**
  String get authErrorPasswordRequired;

  /// Mat khau yeu
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu cần ít nhất 6 ký tự.'**
  String get authErrorWeakPassword;

  /// Email da duoc dung
  ///
  /// In vi, this message translates to:
  /// **'Email này đã có tài khoản, đăng nhập thay vì đăng ký nhé.'**
  String get authErrorEmailInUse;

  /// Tai khoan bi khoa
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này đã bị khóa.'**
  String get authErrorUserDisabled;

  /// Phuong thuc dang nhap chua bat
  ///
  /// In vi, this message translates to:
  /// **'Cách đăng nhập này chưa được bật.'**
  String get authErrorProviderDisabled;

  /// Email da dung voi provider khac
  ///
  /// In vi, this message translates to:
  /// **'Email này đã đăng nhập bằng cách khác. Dùng lại cách đó nhé.'**
  String get authErrorAccountExists;

  /// Dang nhap that bai
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập không thành công, thử lại nhé.'**
  String get authErrorSignInFailed;

  /// Nut nhap ma o buoc chao mung
  ///
  /// In vi, this message translates to:
  /// **'Người ấy đã có Lovy? Nhập mã'**
  String get onboardHaveCode;

  /// Chip danh dau ho so cua minh
  ///
  /// In vi, this message translates to:
  /// **'Là tôi'**
  String get onboardThisIsMe;

  /// Chip chon ho so cua minh
  ///
  /// In vi, this message translates to:
  /// **'Đây là tôi'**
  String get onboardMarkAsMe;

  /// Tieu de muc ket noi trong cai dat
  ///
  /// In vi, this message translates to:
  /// **'Kết nối'**
  String get coupleSection;

  /// Chu thich muc ket noi
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã cho người ấy để cùng xem và thêm kỷ niệm.'**
  String get coupleSectionFootnote;

  /// Dong ma moi
  ///
  /// In vi, this message translates to:
  /// **'Mã của bạn'**
  String get coupleYourCode;

  /// Mo ta dong ma moi
  ///
  /// In vi, this message translates to:
  /// **'Chạm để sao chép'**
  String get coupleYourCodeDesc;

  /// Thong bao da chep ma
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép mã.'**
  String get coupleCodeCopied;

  /// Dong chia se ma
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ mã'**
  String get coupleShareCode;

  /// Tin nhan chia se ma
  ///
  /// In vi, this message translates to:
  /// **'Cùng mình lưu kỷ niệm trên Lovy nhé! Mở app và nhập mã: {code}'**
  String coupleShareMessage(String code);

  /// Dong nhap ma
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã của người ấy'**
  String get coupleEnterCode;

  /// Mo ta dong nhap ma
  ///
  /// In vi, this message translates to:
  /// **'Liên kết với couple mà người ấy đã tạo'**
  String get coupleEnterCodeDesc;

  /// Dong tao ma moi
  ///
  /// In vi, this message translates to:
  /// **'Tạo mã mới'**
  String get coupleNewCode;

  /// Dong da ket noi
  ///
  /// In vi, this message translates to:
  /// **'Đã kết nối với {name}'**
  String couplePairedWith(String name);

  /// Mo ta da ket noi
  ///
  /// In vi, this message translates to:
  /// **'Hai bạn cùng xem và thêm kỷ niệm'**
  String get couplePairedDesc;

  /// Thong bao ket noi thanh cong
  ///
  /// In vi, this message translates to:
  /// **'Đã kết nối với {name}!'**
  String coupleJoined(String name);

  /// Dong huy ket noi
  ///
  /// In vi, this message translates to:
  /// **'Hủy kết nối'**
  String get coupleUnlink;

  /// Tieu de xac nhan huy ket noi
  ///
  /// In vi, this message translates to:
  /// **'Hủy kết nối?'**
  String get coupleUnlinkTitle;

  /// Noi dung xac nhan huy ket noi
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ không còn thấy kỷ niệm chung với {name}. Kỷ niệm vẫn ở lại với người ấy.'**
  String coupleUnlinkBody(String name);

  /// Dong thiet lap lai
  ///
  /// In vi, this message translates to:
  /// **'Thiết lập lại từ đầu'**
  String get coupleReset;

  /// Tieu de xac nhan thiet lap lai
  ///
  /// In vi, this message translates to:
  /// **'Thiết lập lại?'**
  String get coupleResetTitle;

  /// Noi dung xac nhan thiet lap lai
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ hai bạn và mọi kỷ niệm sẽ bị xóa vĩnh viễn.'**
  String get coupleResetBody;

  /// Tieu de sheet nhap ma
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã của người ấy'**
  String get coupleJoinTitle;

  /// Phu de sheet nhap ma
  ///
  /// In vi, this message translates to:
  /// **'Mã gồm 8 ký tự, nằm trong Cài đặt của người ấy.'**
  String get coupleJoinSubtitle;

  /// Goi y o nhap ma
  ///
  /// In vi, this message translates to:
  /// **'Chữ và số, không phân biệt hoa thường'**
  String get coupleJoinHint;

  /// Nut ket noi
  ///
  /// In vi, this message translates to:
  /// **'Kết nối'**
  String get coupleJoinAction;

  /// Tieu de xac nhan thay couple
  ///
  /// In vi, this message translates to:
  /// **'Thay hồ sơ hiện tại?'**
  String get coupleJoinReplaceTitle;

  /// Noi dung xac nhan thay couple
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Hồ sơ bạn đã tạo sẽ được thay bằng hồ sơ của người ấy.} other{Hồ sơ bạn đã tạo và {count} kỷ niệm trong đó sẽ bị xóa, thay bằng hồ sơ của người ấy.}}'**
  String coupleJoinReplaceBody(int count);

  /// Nut xac nhan thay couple
  ///
  /// In vi, this message translates to:
  /// **'Thay và kết nối'**
  String get coupleJoinReplaceConfirm;

  /// Loi ma sai
  ///
  /// In vi, this message translates to:
  /// **'Mã không đúng hoặc đã hết hạn.'**
  String get coupleErrorCodeInvalid;

  /// Loi couple da du
  ///
  /// In vi, this message translates to:
  /// **'Couple này đã đủ hai người.'**
  String get coupleErrorFull;

  /// Loi da co couple
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang kết nối với người khác. Hủy kết nối trước nhé.'**
  String get coupleErrorAlreadyPaired;

  /// Loi khong tim thay couple
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy hồ sơ couple.'**
  String get coupleErrorNotFound;

  /// Loi khong tim thay ky niem
  ///
  /// In vi, this message translates to:
  /// **'Kỷ niệm này không còn nữa.'**
  String get memoryErrorNotFound;

  /// Mo ta tai khoan dang dang nhap
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng {provider, select, google{Google} facebook{Facebook} other{email}}'**
  String settingsSignedInWith(String provider);

  /// Dong xoa tai khoan
  ///
  /// In vi, this message translates to:
  /// **'Xóa tài khoản'**
  String get settingsDeleteAccount;

  /// Tieu de xac nhan xoa tai khoan
  ///
  /// In vi, this message translates to:
  /// **'Xóa tài khoản?'**
  String get settingsDeleteAccountTitle;

  /// Noi dung xac nhan xoa tai khoan
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản sẽ bị xóa vĩnh viễn. Nếu bạn đang ở một mình trong couple, mọi kỷ niệm cũng bị xóa.'**
  String get settingsDeleteAccountBody;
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
