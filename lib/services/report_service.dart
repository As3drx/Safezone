import 'dart:convert';
import 'package:http/http.dart' as http;
import '../main.dart';
import 'auth_service.dart';

class ReportService {
  ReportService._();
  static final ReportService instance = ReportService._();

  static const String baseUrl = 'http://192.168.1.133/safezone/api';

  Future<List<ReportModel>> getReports() async {
    final url = Uri.parse('$baseUrl/reports_list.php');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => ReportModel.fromJson(json)).toList();
      } else {
        throw ApiException(
            'Failed to load reports. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Failed to connect to the server: $e');
    }
  }
}
