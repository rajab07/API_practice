import 'package:api_practice/UserApi/model.dart';
import 'package:api_practice/UserApi/service.dart';
import 'package:get/get.dart';

class UserApiModelController extends GetxController {
  var isLoading = true.obs;
  var listUserData = <userApiModel>[].obs;

  Future<void> fetchUserData() async {
    try {
      isLoading(true);
      var userApiData = await userApiService().fetchUserApiData(); 

      listUserData.clear();
      listUserData.addAll(userApiData); 
    } catch (e) {
      print("Error fetching data: $e");
    } finally {
      isLoading(false); 
    }
  }
   @override 
   void onInit(){
    fetchUserData();
    super.onInit();
   }
}
