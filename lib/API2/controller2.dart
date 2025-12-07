import 'package:api_practice/API2/model2.dart';
import 'package:api_practice/API2/services2.dart';
import 'package:get/get.dart';

class ApiController2 extends GetxController {
  var isLoading = true.obs;
  var userList = <PracticeAPI2>[].obs;

  fetchUers() async {
    try {
      isLoading(true);
      var userData = await ApiService2().fetchUserData(); // single object
      userList.clear();
      userList.add(userData); // ✅ add one object, not a list
    } catch (e) {
      print("Error Fetching Data: $e");
    } finally {
      isLoading(false);
    }
  }

  @override
  void onInit() {
    fetchUers();
    super.onInit();
  }
}
