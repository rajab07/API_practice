import 'dart:convert';
import 'package:api_practice/API2/model2.dart';
import 'package:http/http.dart' as http;

class ApiService2 {
  Future<PracticeAPI2> fetchUserData() async {
    var response = await http.get(
      Uri.parse("https://jsonplaceholder.org/posts/1"),
    );

    if (response.statusCode == 200) {
      return PracticeAPI2.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Network Error Occurred");
    }
  }
}
