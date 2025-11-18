import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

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

  AppUser(
      {required this.id,
      required this.firstName,
      required this.lastName,
      required this.username,
      required this.email,
      this.phoneNumber});

  String get fullName => '$firstName $lastName'.trim();

  factory AppUser.fromJson(Map<String, dynamic> data) {
    return AppUser(
      id: data['user_id'] ?? data['id'], // Handles both login and saved data
      firstName: data['first_name'],
      lastName: data['last_name'],
      username: data['username'],
      email: data['email'],
      phoneNumber: data['phone_number'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'username': username,
      'email': email,
      'phone_number': phoneNumber,
    };
  }
}

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const String baseUrl = 'http://192.168.1.133/safezone/api';

  AppUser? currentUser;
  // Saving session
  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('userData')) {
      return false;
    }

    final extractedUserData = prefs.getString('userData');
    if (extractedUserData == null) return false;

    final userData = jsonDecode(extractedUserData) as Map<String, dynamic>;

    currentUser = AppUser.fromJson(userData);
    notifyListeners();
    return true;
  }

  Future<AppUser> login(
      {required String identifier, required String password}) async {
    final url = Uri.parse('$baseUrl/login.php');
    final response = await http
        .post(url, body: {'identifier': identifier, 'password': password});
    final data = jsonDecode(response.body);

    if (data['status'] == 'success') {
      final user = AppUser.fromJson(data);
      currentUser = user;

      // Save user data
      final prefs = await SharedPreferences.getInstance();
      final userData = jsonEncode(user.toJson());
      await prefs.setString('userData', userData);

      return user;
    } else {
      throw ApiException(data['message'] ?? 'Invalid login details');
    }
  }

  Future<void> updateFcmToken(String token) async {
    if (currentUser == null) return;

    final url = Uri.parse('$baseUrl/update_fcm_token.php');
    try {
      final response = await http.post(url, body: {
        'user_id': currentUser!.id.toString(),
        'fcm_token': token,
      });
      final data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        print('FCM Token updated successfully!');
      } else {
        print('Failed to update FCM token: ${data['message']}');
      }
    } catch (e) {
      print('Error updating FCM token: $e');
    }
  }

  Future<void> register(
      {required String firstName,
      required String lastName,
      required String username,
      required String email,
      required String phoneNumber,
      required String password}) async {
    final url = Uri.parse('$baseUrl/register.php');
    final response = await http.post(url, body: {
      'first_name': firstName,
      'last_name': lastName,
      'username': username,
      'email': email,
      'phone_number': phoneNumber,
      'password': password
    });
    final data = jsonDecode(response.body);
    if (data['status'] != 'success') {
      throw ApiException(data['message'] ?? 'An unknown error occurred');
    }
  }

  Future<void> updateProfile(
      {required int userId,
      required String fullName,
      required String username,
      required String email,
      required String phoneNumber}) async {
    final url = Uri.parse('$baseUrl/update_profile.php');
    final response = await http.post(url, body: {
      'user_id': userId.toString(),
      'full_name': fullName,
      'username': username,
      'email': email,
      'phone_number': phoneNumber
    });
    final data = jsonDecode(response.body);
    if (data['status'] != 'success') {
      throw ApiException(data['message'] ?? 'Failed to update profile');
    }
    if (currentUser != null) {
      currentUser!.username = username;
    }
  }

  Future<void> logout() async {
    currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userData');
  }

  void notifyListeners() {}
}
