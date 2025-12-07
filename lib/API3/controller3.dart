import 'package:api_practice/API3/model3.dart';
import 'package:api_practice/API3/service3.dart';
import 'package:get/get.dart';

class ControllerAPI3 extends GetxController{
  var isLoading=true.obs;
  var listApiData=<PracticeAPI3>[].obs;
  fetchData()async{
   try{
    var APIdata= await serviceAPI3().fetchAPIData();
    listApiData.clear();
    listApiData.add(APIdata);
   }catch(e){
    print("Error in Fetching Data: $e");
   }finally{
    isLoading(false);
   }


  }
 
  @override
  void onInit() {
    fetchData();
    super.onInit();
  }
}