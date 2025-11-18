import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class AppUser {
  final int id;
  String firstName;
  String lastName;
  String username;
  String email;
  String? phoneNumber;

  AppUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    this.phoneNumber,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory AppUser.fromJson(Map<String, dynamic> data) {
    return AppUser(
      id: data['user_id'],
      firstName: data['first_name'],
      lastName: data['last_name'],
      username: data['username'],
      email: data['email'],
      phoneNumber: data['phone_number'],
    );
  }
}

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  // Same for main
  static const String baseUrl = 'http://192.168.1.133/safezone/api';

  AppUser? currentUser;

  Future<void> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/register.php');
    final response = await http.post(url, body: {
      'first_name': firstName,
      'last_name': lastName,
      'username': username,
      'email': email,
      'phone_number': phoneNumber,
      'password': password,
    });
    final data = jsonDecode(response.body);
    if (data['status'] != 'success') {
      throw ApiException(data['message'] ?? 'حدث خطأ غير معروف');
    }
  }

  Future<AppUser> login({
    required String identifier,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/login.php');
    final response = await http.post(url, body: {
      'identifier': identifier,
      'password': password,
    });
    final data = jsonDecode(response.body);
    if (data['status'] == 'success') {
      final user = AppUser.fromJson(data);
      currentUser = user;
      return user;
    } else {
      throw ApiException(data['message'] ?? 'بيانات الدخول غير صحيحة');
    }
  }

  Future<void> updateProfile({
    required int userId,
    required String fullName,
    required String username,
    required String email,
    required String phoneNumber,
  }) async {
    final url = Uri.parse('$baseUrl/update_profile.php');
    final response = await http.post(url, body: {
      'user_id': userId.toString(),
      'full_name': fullName,
      'username': username,
      'email': email,
      'phone_number': phoneNumber,
    });
    final data = jsonDecode(response.body);
    if (data['status'] != 'success') {
      throw ApiException(data['message'] ?? 'Failed to update profile');
    }
  }

  void logout() {
    currentUser = null;
  }
}
