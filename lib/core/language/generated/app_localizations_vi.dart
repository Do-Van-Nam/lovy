// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class LVi extends L {
  LVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'Lovy';

  @override
  String get commonSave => 'Lưu';

  @override
  String get commonDone => 'Xong';

  @override
  String get commonCancel => 'Huỷ';

  @override
  String get commonDelete => 'Xoá';

  @override
  String get commonShare => 'Chia sẻ';

  @override
  String get commonBack => 'Quay lại';

  @override
  String get commonEdit => 'Sửa';

  @override
  String commonPhotos(int count) {
    return '$count ảnh';
  }

  @override
  String get homeTogether => 'đang bên nhau';

  @override
  String get homeCounterLabel => 'Ngày bên nhau';

  @override
  String homeCounterSince(String date) {
    return 'kể từ $date';
  }

  @override
  String homeMilestone(int years, int days) {
    return '♥ $years năm — còn $days ngày';
  }

  @override
  String homeMessageHint(String name) {
    return 'Nhắn cho $name…';
  }

  @override
  String homeMessageSent(String name) {
    return 'Đã gửi tới $name';
  }

  @override
  String homeReactionSent(String emoji) {
    return 'Đã gửi $emoji';
  }

  @override
  String homeAgeLine(int age, String date) {
    return '$age tuổi · $date';
  }

  @override
  String get homeNotifications => 'Thông báo';

  @override
  String get homeNoNotifications => 'Chưa có thông báo mới';

  @override
  String cameraSendTo(String name) {
    return 'Gửi tới $name';
  }

  @override
  String get cameraCaptionHint => 'Thêm ghi chú…';

  @override
  String get cameraDefaultCaption => 'Nhớ em 💗';

  @override
  String cameraHint(String name) {
    return 'Ảnh sẽ hiện ngay trên màn hình của $name';
  }

  @override
  String get cameraModePhoto => 'Ảnh';

  @override
  String get cameraModeVideo => 'Video 5s';

  @override
  String get cameraFlash => 'Đèn flash';

  @override
  String get cameraFlip => 'Đổi camera';

  @override
  String get cameraGallery => 'Thư viện';

  @override
  String get cameraClose => 'Đóng';

  @override
  String cameraSent(String name) {
    return 'Đã gửi cho $name';
  }

  @override
  String get cameraEmpty => 'Chọn một ảnh để gửi';

  @override
  String get cameraPermissionDenied =>
      'Lovy chưa được phép dùng camera. Hãy bật quyền camera trong Cài đặt.';

  @override
  String get cameraUnavailable => 'Không mở được camera trên thiết bị này';

  @override
  String get cameraFlashUnavailable => 'Camera này không có đèn flash';

  @override
  String get cameraCaptureFailed => 'Chụp ảnh không thành công, thử lại nhé';

  @override
  String get onboardWelcomeTitle => 'Chào mừng tới Lovy';

  @override
  String get onboardWelcomeBody =>
      'Nơi cất giữ từng ngày bên nhau, từng bức ảnh và kỷ niệm của hai bạn.';

  @override
  String get onboardStart => 'Bắt đầu';

  @override
  String get onboardNext => 'Tiếp tục';

  @override
  String get onboardFinish => 'Hoàn tất';

  @override
  String get onboardSinceTitle => 'Hai bạn bắt đầu yêu từ ngày nào?';

  @override
  String get onboardSinceBody => 'Lovy sẽ đếm từng ngày bên nhau kể từ hôm đó.';

  @override
  String get onboardSincePick => 'Chọn ngày';

  @override
  String onboardSinceDays(String count) {
    return '$count ngày bên nhau';
  }

  @override
  String get onboardCoupleTitle => 'Giới thiệu về hai bạn';

  @override
  String get onboardCoupleBody =>
      'Tên, biệt danh và ngày sinh sẽ hiện trên màn hình chính.';

  @override
  String get onboardHim => 'Nam';

  @override
  String get onboardHer => 'Nữ';

  @override
  String get onboardAddAvatar => 'Thêm ảnh đại diện';

  @override
  String get onboardBirthdayPick => 'Chọn ngày sinh';

  @override
  String get onboardNameRequired => 'Hãy nhập tên';

  @override
  String get onboardBirthdayRequired => 'Hãy chọn ngày sinh';

  @override
  String get onboardCoupleIncomplete =>
      'Điền tên và ngày sinh của cả hai để tiếp tục';

  @override
  String get memoriesTitle => 'Kỷ niệm';

  @override
  String memoriesMoments(int count) {
    return '$count khoảnh khắc';
  }

  @override
  String get memoriesTabGrid => 'Lưới ảnh';

  @override
  String get memoriesTabCalendar => 'Lịch';

  @override
  String get memoriesCreate => 'Tạo kỷ niệm';

  @override
  String get memoriesStatPhotos => 'ảnh';

  @override
  String get memoriesStatMonths => 'tháng';

  @override
  String get memoriesEmptyTitle => 'Chưa có kỷ niệm nào';

  @override
  String get memoriesEmptyDesc =>
      'Chụp một tấm ảnh hoặc tạo kỷ niệm đầu tiên của hai người.';

  @override
  String memoriesPhotoBy(String names, int count) {
    return '$names · $count ảnh';
  }

  @override
  String get memoriesDayPick => 'Kỷ niệm trong ngày này';

  @override
  String get memoryDetailTitle => 'Chi tiết kỷ niệm';

  @override
  String get memoryEditTitle => 'Sửa kỷ niệm';

  @override
  String get memoryCreateTitle => 'Kỷ niệm mới';

  @override
  String get memoryFieldName => 'Tên kỷ niệm';

  @override
  String get memoryFieldNote => 'Ghi chú';

  @override
  String get memoryFieldDate => 'Ngày';

  @override
  String get memoryFieldPhotos => 'Ảnh đã chọn';

  @override
  String get memoryChangeCover => 'Đổi ảnh bìa';

  @override
  String get memorySave => 'Lưu kỷ niệm';

  @override
  String get memoryDelete => 'Xóa kỷ niệm';

  @override
  String get memoryDeleteConfirm => 'Xoá kỷ niệm này?';

  @override
  String get memoryDeleteConfirmDesc =>
      'Ảnh và ghi chú của kỷ niệm sẽ bị xoá vĩnh viễn.';

  @override
  String get memoryNoteHint => 'Hôm đó có gì đáng nhớ?';

  @override
  String get memoryNameHint => 'Đặt tên cho kỷ niệm';

  @override
  String get memoryNeedPhoto => 'Chọn ít nhất một ảnh';

  @override
  String get memoryAddPhotos => 'Thêm ảnh';

  @override
  String get profileSheetTitle => 'Sửa thông tin';

  @override
  String get profileSheetSubtitle =>
      'Thông tin này hiện trên trang chủ của hai người';

  @override
  String get profileChangeAvatar => 'Đổi ảnh đại diện';

  @override
  String get profileFieldName => 'Tên';

  @override
  String get profileFieldNickname => 'Nickname';

  @override
  String get profileFieldBirthday => 'Ngày sinh';

  @override
  String get profileFieldZodiac => 'Cung hoàng đạo';

  @override
  String get profileSaveChanges => 'Lưu thay đổi';

  @override
  String get counterSheetTitle => 'Ngày bên nhau';

  @override
  String get counterSheetSubtitle =>
      'Chọn ngày bắt đầu để app đếm giúp hai người';

  @override
  String counterDaysSince(String date) {
    return 'ngày kể từ $date';
  }

  @override
  String get counterFieldStart => 'Ngày bắt đầu';

  @override
  String get counterFieldLabel => 'Nhãn hiển thị';

  @override
  String get counterFieldReminder => 'Nhắc kỷ niệm hằng năm';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsGeneral => 'Chung';

  @override
  String get settingsAccount => 'Tài khoản';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get settingsLanguageDescVi => 'Đang dùng Tiếng Việt';

  @override
  String get settingsLanguageDescEn => 'Đang dùng Tiếng Anh';

  @override
  String get settingsNotifications => 'Thông báo';

  @override
  String get settingsWidget => 'Widget màn hình chính';

  @override
  String get settingsWidgetDesc => 'Ghim ảnh mới nhất ra màn hình chính';

  @override
  String get settingsTheme => 'Giao diện tối';

  @override
  String get settingsThemeDesc => 'Đổi giữa nền sáng và nền tối';

  @override
  String get settingsLogout => 'Đăng xuất';

  @override
  String get settingsOpen => 'Cài đặt';

  @override
  String get zodiacAries => 'Cung Bạch Dương';

  @override
  String get zodiacTaurus => 'Cung Kim Ngưu';

  @override
  String get zodiacGemini => 'Cung Song Tử';

  @override
  String get zodiacCancer => 'Cung Cự Giải';

  @override
  String get zodiacLeo => 'Cung Sư Tử';

  @override
  String get zodiacVirgo => 'Cung Xử Nữ';

  @override
  String get zodiacLibra => 'Cung Thiên Bình';

  @override
  String get zodiacScorpio => 'Cung Bọ Cạp';

  @override
  String get zodiacSagittarius => 'Cung Nhân Mã';

  @override
  String get zodiacCapricorn => 'Cung Ma Kết';

  @override
  String get zodiacAquarius => 'Cung Bảo Bình';

  @override
  String get zodiacPisces => 'Cung Song Ngư';

  @override
  String get commonRetry => 'Thử lại';

  @override
  String get errorGeneric => 'Có lỗi xảy ra, thử lại sau nhé.';

  @override
  String get errorNetwork =>
      'Không kết nối được máy chủ. Kiểm tra mạng rồi thử lại nhé.';

  @override
  String get errorSessionExpired =>
      'Phiên đăng nhập đã hết hạn, đăng nhập lại nhé.';

  @override
  String get errorRateLimited =>
      'Bạn thao tác hơi nhanh, đợi một chút rồi thử lại nhé.';

  @override
  String get errorPhotoTooLarge => 'Ảnh quá lớn (tối đa 15 MB).';

  @override
  String get errorInvalidInput => 'Thông tin chưa hợp lệ, kiểm tra lại nhé.';

  @override
  String get authTitle => 'Lưu giữ từng ngày bên nhau';

  @override
  String get authSubtitle =>
      'Đăng nhập để cùng người ấy lưu kỷ niệm trên mọi thiết bị.';

  @override
  String get authWithGoogle => 'Tiếp tục với Google';

  @override
  String get authWithFacebook => 'Tiếp tục với Facebook';

  @override
  String get authWithEmail => 'Dùng email';

  @override
  String get authEmailSignInTitle => 'Đăng nhập';

  @override
  String get authEmailSignUpTitle => 'Tạo tài khoản';

  @override
  String get authFieldEmail => 'Email';

  @override
  String get authFieldEmailHint => 'ban@email.com';

  @override
  String get authFieldPassword => 'Mật khẩu';

  @override
  String get authSignIn => 'Đăng nhập';

  @override
  String get authSignUp => 'Đăng ký';

  @override
  String get authForgotPassword => 'Quên mật khẩu?';

  @override
  String get authNoAccount => 'Chưa có tài khoản? Đăng ký';

  @override
  String get authHaveAccount => 'Đã có tài khoản? Đăng nhập';

  @override
  String get authResetTitle => 'Đặt lại mật khẩu';

  @override
  String get authResetSubtitle =>
      'Nhập email, Lovy sẽ gửi link đặt lại mật khẩu.';

  @override
  String get authResetSend => 'Gửi link';

  @override
  String authResetSent(String email) {
    return 'Đã gửi link đặt lại mật khẩu tới $email.';
  }

  @override
  String get authVerifyTitle => 'Xác minh email';

  @override
  String authVerifySubtitle(String email) {
    return 'Lovy đã gửi link xác minh tới $email. Mở link rồi quay lại đây nhé.';
  }

  @override
  String get authVerifyDone => 'Mình đã xác minh';

  @override
  String get authVerifyResend => 'Gửi lại email';

  @override
  String get authVerifyResent => 'Đã gửi lại email xác minh.';

  @override
  String get authEmailNotVerified =>
      'Email chưa được xác minh. Mở link trong hộp thư rồi thử lại nhé.';

  @override
  String get authErrorWrongCredentials => 'Email hoặc mật khẩu không đúng.';

  @override
  String get authErrorInvalidEmail => 'Email chưa đúng định dạng.';

  @override
  String get authErrorPasswordRequired => 'Nhập mật khẩu nhé.';

  @override
  String get authErrorWeakPassword => 'Mật khẩu cần ít nhất 6 ký tự.';

  @override
  String get authErrorEmailInUse =>
      'Email này đã có tài khoản, đăng nhập thay vì đăng ký nhé.';

  @override
  String get authErrorUserDisabled => 'Tài khoản này đã bị khóa.';

  @override
  String get authErrorProviderDisabled => 'Cách đăng nhập này chưa được bật.';

  @override
  String get authErrorAccountExists =>
      'Email này đã đăng nhập bằng cách khác. Dùng lại cách đó nhé.';

  @override
  String get authErrorSignInFailed =>
      'Đăng nhập không thành công, thử lại nhé.';

  @override
  String get onboardHaveCode => 'Người ấy đã có Lovy? Nhập mã';

  @override
  String get onboardThisIsMe => 'Là tôi';

  @override
  String get onboardMarkAsMe => 'Đây là tôi';

  @override
  String get coupleSection => 'Kết nối';

  @override
  String get coupleSectionFootnote =>
      'Gửi mã cho người ấy để cùng xem và thêm kỷ niệm.';

  @override
  String get coupleYourCode => 'Mã của bạn';

  @override
  String get coupleYourCodeDesc => 'Chạm để sao chép';

  @override
  String get coupleCodeCopied => 'Đã sao chép mã.';

  @override
  String get coupleShareCode => 'Chia sẻ mã';

  @override
  String coupleShareMessage(String code) {
    return 'Cùng mình lưu kỷ niệm trên Lovy nhé! Mở app và nhập mã: $code';
  }

  @override
  String get coupleEnterCode => 'Nhập mã của người ấy';

  @override
  String get coupleEnterCodeDesc => 'Liên kết với couple mà người ấy đã tạo';

  @override
  String get coupleNewCode => 'Tạo mã mới';

  @override
  String couplePairedWith(String name) {
    return 'Đã kết nối với $name';
  }

  @override
  String get couplePairedDesc => 'Hai bạn cùng xem và thêm kỷ niệm';

  @override
  String coupleJoined(String name) {
    return 'Đã kết nối với $name!';
  }

  @override
  String get coupleUnlink => 'Hủy kết nối';

  @override
  String get coupleUnlinkTitle => 'Hủy kết nối?';

  @override
  String coupleUnlinkBody(String name) {
    return 'Bạn sẽ không còn thấy kỷ niệm chung với $name. Kỷ niệm vẫn ở lại với người ấy.';
  }

  @override
  String get coupleReset => 'Thiết lập lại từ đầu';

  @override
  String get coupleResetTitle => 'Thiết lập lại?';

  @override
  String get coupleResetBody =>
      'Hồ sơ hai bạn và mọi kỷ niệm sẽ bị xóa vĩnh viễn.';

  @override
  String get coupleJoinTitle => 'Nhập mã của người ấy';

  @override
  String get coupleJoinSubtitle =>
      'Mã gồm 8 ký tự, nằm trong Cài đặt của người ấy.';

  @override
  String get coupleJoinHint => 'Chữ và số, không phân biệt hoa thường';

  @override
  String get coupleJoinAction => 'Kết nối';

  @override
  String get coupleJoinReplaceTitle => 'Thay hồ sơ hiện tại?';

  @override
  String coupleJoinReplaceBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Hồ sơ bạn đã tạo và $count kỷ niệm trong đó sẽ bị xóa, thay bằng hồ sơ của người ấy.',
      zero: 'Hồ sơ bạn đã tạo sẽ được thay bằng hồ sơ của người ấy.',
    );
    return '$_temp0';
  }

  @override
  String get coupleJoinReplaceConfirm => 'Thay và kết nối';

  @override
  String get coupleErrorCodeInvalid => 'Mã không đúng hoặc đã hết hạn.';

  @override
  String get coupleErrorFull => 'Couple này đã đủ hai người.';

  @override
  String get coupleErrorAlreadyPaired =>
      'Bạn đang kết nối với người khác. Hủy kết nối trước nhé.';

  @override
  String get coupleErrorNotFound => 'Không tìm thấy hồ sơ couple.';

  @override
  String get memoryErrorNotFound => 'Kỷ niệm này không còn nữa.';

  @override
  String settingsSignedInWith(String provider) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'google': 'Google',
      'facebook': 'Facebook',
      'other': 'email',
    });
    return 'Đăng nhập bằng $_temp0';
  }

  @override
  String get settingsDeleteAccount => 'Xóa tài khoản';

  @override
  String get settingsDeleteAccountTitle => 'Xóa tài khoản?';

  @override
  String get settingsDeleteAccountBody =>
      'Tài khoản sẽ bị xóa vĩnh viễn. Nếu bạn đang ở một mình trong couple, mọi kỷ niệm cũng bị xóa.';
}
