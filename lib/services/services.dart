import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:api_practice/Model/model.dart';

class ApiService {
  Future<PractuceApi1> fetchSingleItem(int id) async {
    final url = Uri.parse("https://jsonplaceholder.org/posts/$id"); // change to your actual API
    final response = await http.get(url);

    if (response.statusCode == 200) {
      // ✅ decode JSON string to Map
      final jsonData = jsonDecode(response.body);

      // ✅ pass decoded Map to fromJson()
      return PractuceApi1.fromJson(jsonData);
    } else {
      throw Exception('Failed to load data');
    }
  }
}
