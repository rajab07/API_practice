import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:api_practice/UserApi/model.dart';

class userApiService {
  Future<List<userApiModel>> fetchUserApiData() async {
    final response = await http.get(Uri.parse("https://jsonplaceholder.org/users"));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      // ✅ Convert each item in the list into userApiModel
      return data.map((e) => userApiModel.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load users");
    }
  }
}
