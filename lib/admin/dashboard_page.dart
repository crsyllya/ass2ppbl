// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../utils/theme.dart';
// import '../../providers/event_provider.dart';
// import '../../services/database_helpers.dart';

// class DashboardPage extends StatefulWidget {
//   const DashboardPage({super.key});

//   @override
//   State<DashboardPage> createState() => _DashboardPageState();
// }

// class _DashboardPageState extends State<DashboardPage> {
//   Map<String, int> stats = {};
//   bool loading = true;

//   @override
//   void initState() {
//     super.initState();
//     _load();
//   }

//   Future<void> _load() async {
//     final db = DatabaseHelper.instance;

//     final res = await Future.wait([
//       db.countUsersByRole('visitor'),
//       db.countUsersByRole('organizer'),
//       db.countBannedUsers(),
//       db.countAllEvents(),
//       db.countEventsByStatus('pending'),
//       db.countEventsByStatus('approved'),
//       db.countEventsByStatus('rejected'),
//       db.countEventsByStatus('revised'),
//     ]);

//     setState(() {
//       stats = {
//         'visitors': res[0],
//         'organizers': res[1],
//         'banned': res[2],
//         'total': res[3],
//         'pending': res[4],
//         'approved': res[5],
//         'rejected': res[6],
//         'revised': res[7],
//       };
//       loading = false;
//     });

//     context.read<EventProvider>().loadAllEvents();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (loading) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text('Dashboard', style: AppText.h1),
//           const SizedBox(height: 20),

//           Wrap(
//             spacing: 10,
//             runSpacing: 10,
//             children: [
//               _card("Visitors", stats['visitors'].toString()),
//               _card("Organizers", stats['organizers'].toString()),
//               _card("Events", stats['total'].toString()),
//               _card("Pending", stats['pending'].toString()),
//               _card("Approved", stats['approved'].toString()),
//               _card("Rejected", stats['rejected'].toString()),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _card(String title, String value) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       width: 140,
//       decoration: BoxDecoration(
//         color: AppColors.card,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(title, style: AppText.caption),
//           const SizedBox(height: 6),
//           Text(value, style: AppText.h2),
//         ],
//       ),
//     );
//   }
// }