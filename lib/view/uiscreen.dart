import 'package:api_practice/Model/model.dart';
import 'package:api_practice/controllers/controller.dart';
import 'package:api_practice/services/services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ApiScreen extends StatelessWidget {
  const ApiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ Use Get.put() instead of Get.find()
    // This ensures the controller and its dependency are created here safely.
    final ApiController controller = Get.put(
      ApiController(apiService: Get.put(ApiService())),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('GetX API Single Data')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () => controller.fetchItem(1), // fetch id=1
              child: const Text('Fetch Data'),
            ),
            const SizedBox(height: 20),
            Obx(() {
              if (controller.isLoading.value) {
                return const CircularProgressIndicator();
              }

              if (controller.error.value.isNotEmpty) {
                return Text(
                  'Error: ${controller.error.value}',
                  style: const TextStyle(color: Colors.red),
                );
              }

              final PractuceApi1? data = controller.singleItem.value;
              if (data == null) {
                return const Text('No data loaded');
              }

              // ✅ Use Expanded inside a Column only when wrapped properly
              return Expanded(
                child: ListView(
                  children: [
                    Text('ID: ${data.id ?? '-'}'),
                    Text('Title: ${data.title ?? '-'}'),
                    Text('Slug: ${data.slug ?? '-'}'),
                    Text('Category: ${data.category ?? '-'}'),
                    Text('Status: ${data.status ?? '-'}'),
                    Text('Published: ${data.publishedAt ?? '-'}'),
                    const SizedBox(height: 10),
                    Text('Content:\n${data.content ?? 'No content'}'),
                    const SizedBox(height: 10),
                    if (data.image != null && data.image!.isNotEmpty)
                      Image.network(data.image!, height: 200, fit: BoxFit.cover),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
