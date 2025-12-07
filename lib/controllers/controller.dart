
import 'package:api_practice/Model/model.dart';
import 'package:api_practice/services/services.dart';
import 'package:get/get.dart';

class ApiController extends GetxController {
  final ApiService apiService;

  ApiController({required this.apiService});

  // Observables
  Rxn<PractuceApi1> singleItem = Rxn<PractuceApi1>();
  RxBool isLoading = false.obs;
  RxString error = ''.obs;

  // Fetch single item by ID
  Future<void> fetchItem(int id) async {
    try {
      isLoading.value = true;
      error.value = '';
      final result = await apiService.fetchSingleItem(id);
      singleItem.value = result;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
