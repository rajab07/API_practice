import 'dart:convert';

import 'package:api_practice/API3/model3.dart';
import 'package:http/http.dart' as http;

class serviceAPI3{
  Future<PracticeAPI3>fetchAPIData()async{
    var response= await http.get(
      Uri.parse("https://jsonplaceholder.org/posts/1")
    );
    if(response.statusCode==200)
    {
      return PracticeAPI3.fromJson(jsonDecode(response.body));

    }else{
      throw Exception("Network Eroor has been Occured");
    }


  }


}