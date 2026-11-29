import 'package:firebase_auth/firebase_auth.dart';

class AdminAuthService {
  AdminAuthService._();

  // Email được dùng ngầm để giao diện Admin chỉ cần nhập mật khẩu.
  // Mật khẩu KHÔNG được lưu trong mã nguồn.
  static const String adminEmail = 'vitridamua@gmail.com';

  // UID tài khoản Admin đã tạo trong Firebase Authentication.
  static const String adminUid = '0F6H4oNWPSYkjDEfwnJ4GOaXIFU2';

  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static User? get currentUser => _auth.currentUser;

  static Future<bool> isCurrentUserAdmin() async {
    final user = _auth.currentUser;
    return user != null && user.uid == adminUid;
  }

  static Future<void> signInWithPassword(String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: adminEmail,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-user',
        message: 'Không thể xác định tài khoản quản trị.',
      );
    }

    // Kiểm tra UID thay vì chỉ tin vào email.
    if (user.uid != adminUid) {
      await _auth.signOut();
      throw FirebaseAuthException(
        code: 'not-admin',
        message: 'Tài khoản này không có quyền quản trị.',
      );
    }
  }

  static Future<void> signOut() => _auth.signOut();
}
