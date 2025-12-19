import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mtrack_app/models/user_api_model.dart';

class ApiService {
  Future<List<UserApiModel>> fetchTeknisi() async {
    final url = Uri.parse('https://dummyjson.com/users');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> userJson = data['users'];

        return userJson.map((json) => UserApiModel.fromJson(json)).toList();
      } else {
        throw Exception('Gagal mengambil data teknisi. Status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  Future<UserApiModel?> fetchTeknisiById(int id) async {
    final url = Uri.parse('https://dummyjson.com/users/$id');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        return UserApiModel.fromJson(json);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}