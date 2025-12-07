import 'package:flutter/material.dart';
import 'package:api_practice/UserApi/model.dart';

class HomePage extends StatelessWidget {
  final userApiModel user;

  const HomePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${user.firstname ?? ''} ${user.lastname ?? ''}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            _infoTile("Full Name", "${user.firstname ?? ''} ${user.lastname ?? ''}"),
            _infoTile("Email", user.email ?? 'N/A'),
            _infoTile("Birth Date", user.birthDate ?? 'N/A'),
            _infoTile("Phone", user.phone ?? 'N/A'),
            _infoTile("Website", user.website ?? 'N/A'),

            // ✅ null-safety for nested fields
            if (user.address != null)
              _infoTile("Address",
                  "${user.address?.street ?? ''}, ${user.address?.city ?? ''}, ${user.address?.zipcode ?? ''}"),
            if (user.company != null)
              _infoTile("Company", user.company?.name ?? 'N/A'),
            if (user.login != null)
              _infoTile("Username", user.login?.username ?? 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(String title, String value) {
    return Card(
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value),
      ),
    );
  }
}
