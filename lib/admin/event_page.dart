// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../providers/event_provider.dart';

// class EventsPage extends StatelessWidget {
//   const EventsPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final events = context.watch<EventProvider>().allEvents;

//     return ListView.builder(
//       padding: const EdgeInsets.all(16),
//       itemCount: events.length,
//       itemBuilder: (_, i) {
//         final e = events[i];

//         return ListTile(
//           title: Text(e.title),
//           subtitle: Text(e.status),
//         );
//       },
//     );
//   }
// }