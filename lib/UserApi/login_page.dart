import 'package:api_practice/UserApi/home_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:api_practice/UserApi/controller.dart';


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final userController = Get.put(UserApiModelController());

  void login() async {
    await userController.fetchUserData();

    // simulate authentication (replace this with real check if needed)
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    final user = userController.listUserData.firstWhereOrNull(
      (u) => u.email == email && u.login?.password == password,
    );

    if (user != null) {
      Get.off(() => HomePage(user: user)); // navigate to home page
    } else {
      Get.snackbar("Login Failed", "Invalid email or password",
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: login,
              child: const Text("Login"),
            ),
          ],
        ),
      ),
    );
  }
}
