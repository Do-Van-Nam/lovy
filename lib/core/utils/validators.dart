// core/utils/validators.dart
// Các hàm validate input (email, password, phone...)

class Validators {
  Validators._();

  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Email không được để trống';
    final regex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!regex.hasMatch(value)) return 'Email không hợp lệ';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Mật khẩu không được để trống';
    if (value.length < 8) return 'Mật khẩu phải có ít nhất 8 ký tự';
    return null;
  }

  static String? required(String? value, {String fieldName = 'Trường này'}) {
    if (value == null || value.trim().isEmpty) return '$fieldName không được để trống';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.isEmpty) return 'Số điện thoại không được để trống';
    final regex = RegExp(r'^(0|\+84)[0-9]{9}$');
    if (!regex.hasMatch(value)) return 'Số điện thoại không hợp lệ';
    return null;
  }
}
