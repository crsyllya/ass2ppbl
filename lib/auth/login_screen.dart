import 'package:ass2ppbl/organizers/organizer_shell.dart';
import 'package:ass2ppbl/visitors/visitor_shell.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import '../admin/admin_shell.dart';
import '../organizers/organizer_shell.dart';
import '../visitors/visitor_shell.dart';

// ═════════════════════════════════════════════════════════════════════════════
// LOGIN SCREEN
// ═════════════════════════════════════════════════════════════════════════════
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _formKey   = GlobalKey<FormState>();
  bool _obscure    = true;

  @override
  void dispose() {
    _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok   = await auth.login(_emailCtrl.text, _passCtrl.text);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(auth.errorMsg ?? 'Login gagal'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    _routeByRole(auth.role);
  }

  void _routeByRole(String role) {
    Widget dest;
    switch (role) {
      case 'admin':     dest = const AdminShell();     break;
      case 'organizer': dest = const OrganizerShell(); break;
      default:          dest = const VisitorShell();
    }
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => dest));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.card,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: 40),

              // Logo
              Center(child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Text('EventEast',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
              )),
              const SizedBox(height: 28),
              const Text('Welcome Back', style: AppText.h1, textAlign: TextAlign.center),
              const SizedBox(height: 4),
              const Text('Your music events, all in one place',
                  style: AppText.caption, textAlign: TextAlign.center),
              const SizedBox(height: 32),

              // Email
              const Text('Email', style: AppText.h3),
              const SizedBox(height: 6),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(hintText: 'admin@eventeast.com'),
                validator: (v) => v == null || !v.contains('@') ? 'Email tidak valid' : null,
              ),
              const SizedBox(height: 14),

              // Password
              const Text('Password', style: AppText.h3),
              const SizedBox(height: 6),
              TextFormField(
                controller: _passCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  hintText: '········',
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: AppColors.textGrey),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Password wajib diisi' : null,
              ),
              const SizedBox(height: 24),

              // Sign In button
              ElevatedButton(
                onPressed: auth.isLoading ? null : _login,
                child: auth.isLoading
                    ? const SizedBox(height: 20, width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Sign In', style: AppText.button),
              ),
              const SizedBox(height: 20),

              // Register link
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text("Belum punya akun? ", style: AppText.body),
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  child: const Text('Daftar',
                      style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600)),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// REGISTER SCREEN
// ═════════════════════════════════════════════════════════════════════════════
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _formKey     = GlobalKey<FormState>();
  bool _obscure      = true;
  String _role       = 'visitor';

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok   = await auth.register(
      name: _nameCtrl.text, email: _emailCtrl.text,
      password: _passCtrl.text, role: _role,
    );
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(auth.errorMsg ?? 'Registrasi gagal'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    Widget dest = _role == 'organizer' ? const OrganizerShell() : const VisitorShell();
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => dest), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.card,
      appBar: AppBar(title: const Text('Buat Akun')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: 8),

              // Role picker
              Row(children: [
                _RolePicker(label: 'Visitor',   icon: Icons.person_outline,
                    selected: _role == 'visitor',   onTap: () => setState(() => _role = 'visitor')),
                const SizedBox(width: 10),
                _RolePicker(label: 'Organizer', icon: Icons.business_outlined,
                    selected: _role == 'organizer', onTap: () => setState(() => _role = 'organizer')),
              ]),
              const SizedBox(height: 20),

              _Field('Nama Lengkap', _nameCtrl, 'James Miller',
                  validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
              const SizedBox(height: 14),
              _Field('Email', _emailCtrl, 'email@gmail.com',
                  type: TextInputType.emailAddress,
                  validator: (v) => !v!.contains('@') ? 'Email tidak valid' : null),
              const SizedBox(height: 14),
              _Field('Password', _passCtrl, '········',
                  obscure: _obscure, suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: AppColors.textGrey),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  validator: (v) => v!.length < 6 ? 'Minimal 6 karakter' : null),
              const SizedBox(height: 14),
              _Field('Konfirmasi Password', _confirmCtrl, '········',
                  obscure: true,
                  validator: (v) => v != _passCtrl.text ? 'Password tidak cocok' : null),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: auth.isLoading ? null : _register,
                child: auth.isLoading
                    ? const SizedBox(height: 20, width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Buat Akun', style: AppText.button),
              ),
              const SizedBox(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('Sudah punya akun? ', style: AppText.body),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Text('Masuk',
                      style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600)),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

// ─── Helper widgets ────────────────────────────────────────────────────────
class _Field extends StatelessWidget {
  final String label, hint;
  final TextEditingController ctrl;
  final TextInputType type;
  final bool obscure;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  const _Field(this.label, this.ctrl, this.hint, {
    this.type = TextInputType.text, this.obscure = false,
    this.suffixIcon, this.validator,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppText.h3),
      const SizedBox(height: 6),
      TextFormField(
        controller: ctrl, keyboardType: type, obscureText: obscure,
        decoration: InputDecoration(hintText: hint, suffixIcon: suffixIcon),
        validator: validator,
      ),
    ],
  );
}

class _RolePicker extends StatelessWidget {
  final String label; final IconData icon;
  final bool selected; final VoidCallback onTap;
  const _RolePicker({required this.label, required this.icon,
      required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEBF0FF) : AppColors.card,
          border: Border.all(
              color: selected ? AppColors.accent : AppColors.border,
              width: selected ? 1.5 : 1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(children: [
          Icon(icon, color: selected ? AppColors.accent : AppColors.textGrey),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontWeight: FontWeight.w600,
              color: selected ? AppColors.accent : AppColors.textGrey)),
        ]),
      ),
    ),
  );
}