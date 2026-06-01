// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../providers/event_provider.dart';
// import '../../utils/theme.dart';

// class VerifyPage extends StatelessWidget {
//   const VerifyPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final prov = context.watch<EventProvider>();
//     final queue = prov.reviewQueue;

//     return ListView.builder(
//       padding: const EdgeInsets.all(16),
//       itemCount: queue.length,
//       itemBuilder: (_, i) {
//         final e = queue[i];

//         return Card(
//           child: ListTile(
//             title: Text(e.title),
//             subtitle: Text(e.organizerName),
//             trailing: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 IconButton(
//                   icon: const Icon(Icons.check, color: Colors.green),
//                   onPressed: () => prov.approveEvent(e.id!),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.close, color: Colors.red),
//                   onPressed: () => prov.rejectEvent(e.id!),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }