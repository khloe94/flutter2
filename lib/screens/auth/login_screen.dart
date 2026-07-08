import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  UserRole _role = UserRole.employe;
  final _emailCtrl = TextEditingController();
  final _pwdCtrl = TextEditingController();
  bool _showPwd = false;
  final _form = GlobalKey<FormState>();

  static const _green = Color(0xFF1D9E75);
  static const _darkGreen = Color(0xFF0F6E56);
  static const _blue = Color(0xFF3f51b5);
  static const _darkNav = Color(0xFF1a1a2e);

  Color get _accent => _role == UserRole.employe ? _green : _blue;
  List<Color> get _grad => _role == UserRole.employe
      ? [_darkGreen, _green]
      : [_darkNav, _blue];

  @override
  void dispose() {
    _emailCtrl.dispose();
    _pwdCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final route = await auth.login(
      email: _emailCtrl.text.trim(),
      password: _pwdCtrl.text,
    );
    if (route != null && mounted) context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(children: [
          // Header gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _grad)),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.access_time_rounded,
                          color: Colors.white, size: 20)),
                      const SizedBox(width: 10),
                      const Text('Pointage',
                        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white)),
                    ]),
                    const SizedBox(height: 24),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Column(
                        key: ValueKey(_role),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _role == UserRole.employe ? 'Bon retour 👋' : 'Espace Admin',
                            style: const TextStyle(fontSize: 26,
                              fontWeight: FontWeight.w700, color: Colors.white)),
                          const SizedBox(height: 4),
                          Text(
                            _role == UserRole.employe
                              ? 'Connectez-vous pour pointer'
                              : 'Accès sécurisé administrateur',
                            style: TextStyle(fontSize: 13,
                              color: Colors.white.withOpacity(0.72))),
                        ])),
                  ])),
          )),

          // Formulaire
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sélecteur rôle
                  Row(children: [
                    _RoleBtn(
                      label: 'Employé',
                      icon: Icons.person_outline_rounded,
                      selected: _role == UserRole.employe,
                      color: _green,
                      bg: const Color(0xFFE1F5EE),
                      onTap: () => setState(() => _role = UserRole.employe)),
                    const SizedBox(width: 12),
                    _RoleBtn(
                      label: 'Admin',
                      icon: Icons.admin_panel_settings_outlined,
                      selected: _role == UserRole.admin,
                      color: _blue,
                      bg: const Color(0xFFe8eaf6),
                      onTap: () => setState(() => _role = UserRole.admin)),
                  ]),
                  const SizedBox(height: 22),

                  // Email
                  const Text('EMAIL',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                      letterSpacing: 0.7, color: Color(0xFF888888))),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'votre@email.com',
                      prefixIcon: const Icon(Icons.email_outlined, size: 20),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: _accent, width: 1.5))),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Email requis';
                      if (!v.contains('@')) return 'Email invalide';
                      return null;
                    }),
                  const SizedBox(height: 14),

                  // Mot de passe
                  const Text('MOT DE PASSE',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                      letterSpacing: 0.7, color: Color(0xFF888888))),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: _pwdCtrl,
                    obscureText: !_showPwd,
                    decoration: InputDecoration(
                      hintText: '••••••••',
                      prefixIcon: const Icon(Icons.lock_outline, size: 20),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _showPwd ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          size: 20, color: const Color(0xFF888888)),
                        onPressed: () => setState(() => _showPwd = !_showPwd)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: _accent, width: 1.5))),
                    validator: (v) => v == null || v.isEmpty ? 'Mot de passe requis' : null),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: Text('Mot de passe oublié ?',
                        style: TextStyle(color: _accent, fontSize: 13)))),

                  // Erreur API
                  if (auth.error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCEBEB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFF09595), width: 0.5)),
                      child: Row(children: [
                        const Icon(Icons.error_outline, color: Color(0xFFE24B4A), size: 16),
                        const SizedBox(width: 8),
                        Expanded(child: Text(auth.error!,
                          style: const TextStyle(color: Color(0xFFE24B4A), fontSize: 13))),
                      ])),
                    const SizedBox(height: 14),
                  ],

                  // Bouton connexion
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: auth.isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))),
                      child: auth.isLoading
                        ? const SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                        : const Text('Se connecter',
                            style: TextStyle(fontSize: 15,
                              fontWeight: FontWeight.w700, color: Colors.white)))),
                  const SizedBox(height: 18),

                  Center(child: Text(
                    _role == UserRole.employe
                      ? 'Identifiants fournis par votre administrateur.'
                      : 'Accès réservé aux administrateurs.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12,
                      color: Color(0xFFAAAAAA), height: 1.5))),
                ])))
        ])));
  }
}

class _RoleBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color, bg;
  final VoidCallback onTap;
  const _RoleBtn({required this.label, required this.icon, required this.selected,
    required this.color, required this.bg, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? bg : const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : const Color(0xFFDDDDDD),
            width: selected ? 1.5 : 0.5)),
        child: Column(children: [
          Icon(icon, color: selected ? color : const Color(0xFF999999), size: 22),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            color: selected ? color : const Color(0xFF888888))),
        ]))));
}