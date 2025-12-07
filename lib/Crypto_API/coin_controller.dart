import 'dart:convert';
import 'package:api_practice/Crypto_API/coin_model.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class CoinController extends GetxController {
  RxBool isLoading = true.obs;
  RxList<Coin> listCoin = <Coin>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchCoins();
  }

  fetchCoins() async {
    try {
      isLoading(true);

      // ✅ Use public API (no authentication required)
      var url = Uri.parse(
          "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd");
      var response = await http.get(url);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        listCoin.value =
            (data as List).map((e) => Coin.fromJson(e)).toList();
        print("✅ Loaded ${listCoin.length} coins");
      } else {
        print("HTTP error: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching coins: $e");
    } finally {
      isLoading(false);
    }
  }
}
