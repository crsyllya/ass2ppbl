// import 'package:flutter/material.dart';
// import '../../services/database_helpers.dart';
// import '../../models/model.dart';

// class UsersPage extends StatefulWidget {
//   const UsersPage({super.key});

//   @override
//   State<UsersPage> createState() => _UsersPageState();
// }

// class _UsersPageState extends State<UsersPage> {
//   List<UserModel> users = [];
//   bool loading = true;

//   @override
//   void initState() {
//     super.initState();
//     _load();
//   }

//   Future<void> _load() async {
//     final data = await DatabaseHelper.instance.getAllUsers();
//     setState(() {
//       users = data;
//       loading = false;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (loading) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     return ListView.builder(
//       padding: const EdgeInsets.all(16),
//       itemCount: users.length,
//       itemBuilder: (_, i) {
//         final u = users[i];

//         return ListTile(
//           title: Text(u.name),
//           subtitle: Text(u.email),
//           trailing: Text(u.role),
//         );
//       },
//     );
//   }
// }