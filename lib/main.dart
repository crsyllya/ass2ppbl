import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/event_provider.dart';
import 'providers/ticket_provider.dart';
import 'utils/theme.dart';
import '../auth/login_screen.dart';
import '../admin/admin_shell.dart';
import '../organizers/organizer_shell.dart';
import '../visitors/visitor_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EventEastApp());
}

class EventEastApp extends StatelessWidget {
  const EventEastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => TicketProvider()),
      ],
      child: MaterialApp(
        title: 'EventEast',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: const SplashScreen(),
      ),
    );
  }
}

// ─── Splash: cek session lalu arahkan ke halaman yang tepat ───────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    final auth = context.read<AuthProvider>();
    await auth.tryAutoLogin();

    if (!mounted) return;
    _navigate(auth);
  }

  void _navigate(AuthProvider auth) {
    if (!auth.isLoggedIn) {
      _go(const LoginScreen());
      return;
    }
    switch (auth.role) {
      case 'admin':
        _go(const AdminShell());
        break;
      case 'organizer':
        _go(const OrganizerShell());
        break;
      default:
        _go(const VisitorShell());
    }
  }

  void _go(Widget screen) {
    Navigator.pushReplacement(
      context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text('EventEast',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800,
                    color: Colors.white, letterSpacing: -0.5)),
          ),
          const SizedBox(height: 32),
          const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
        ]),
      ),
    );
  }
}