import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';

class CreerEntrepriseScreen extends StatefulWidget {
  const CreerEntrepriseScreen({super.key});
  @override
  State<CreerEntrepriseScreen> createState() => _CreerEntrepriseScreenState();
}

class _CreerEntrepriseScreenState extends State<CreerEntrepriseScreen> {
  final _form = GlobalKey<FormState>();
  final _nomEnt = TextEditingController();
  final _nom = TextEditingController();
  final _prenom = TextEditingController();
  final _email = TextEditingController();
  final _pwd = TextEditingController();
  final _pwdC = TextEditingController();
  String _type = 'SARL';
  bool _showPwd = false;

  @override
  void dispose() {
    _nomEnt.dispose(); _nom.dispose(); _prenom.dispose();
    _email.dispose(); _pwd.dispose(); _pwdC.dispose();
    super.dispose();
  }

  Future<void> _creer() async {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();

    // ✅ CORRECTION ICI SEULEMENT
    final route = await auth.creerEntreprise({
      'nomEntreprise': _nomEnt.text.trim(),
      'typeStructure': _type,
      'nom': _nom.text.trim(),
      'prenom': _prenom.text.trim(),
      'email': _email.text.trim(),
      'motDePasse': _pwd.text,
    });

    if (route != null && mounted) context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 140, pinned: true,
          backgroundColor: const Color(0xFF1D9E75),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => context.go('/onboarding')),
          flexibleSpace: FlexibleSpaceBar(background: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF0F6E56), Color(0xFF1D9E75)])),
            padding: const EdgeInsets.fromLTRB(24, 70, 24, 20),
            child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 32, height: 32,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(9)),
                  child: const Icon(Icons.access_time_rounded, color: Colors.white, size: 18)),
                const SizedBox(width: 8),
                const Text('Pointage', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 8),
              const Text('Créer mon entreprise', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
              Text('Compte administrateur inclus', style: TextStyle(color: Colors.white.withOpacity(0.72), fontSize: 13)),
            ])))),

        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            if (auth.error != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCEBEB), borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFF09595), width: 0.5)),
                child: Row(children: [
                  const Icon(Icons.error_outline, color: Color(0xFFE24B4A), size: 16),
                  const SizedBox(width: 8),
                  Expanded(child: Text(auth.error!, style: const TextStyle(color: Color(0xFFE24B4A), fontSize: 13))),
                ])),
              const SizedBox(height: 16),
            ],

            const _SLabel('VOTRE ENTREPRISE'),
            const SizedBox(height: 10),
            _F(ctrl: _nomEnt, label: "Nom de l'entreprise", icon: Icons.business_outlined,
              validator: (v) => v!.isEmpty ? 'Requis' : null),

            const SizedBox(height: 12),
            DropdownButtonFormField<String>(value: _type,
              decoration: const InputDecoration(labelText: 'Type de structure',
                prefixIcon: Icon(Icons.category_outlined, size: 20)),
              items: ['SARL','SA','SAS','EURL','Association','Autre']
                .map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) { if (v != null) setState(() => _type = v); }),

            const SizedBox(height: 22),

            const _SLabel('COMPTE ADMINISTRATEUR'),
            const SizedBox(height: 10),

            Row(children: [
              Expanded(child: _F(ctrl: _prenom, label: 'Prénom', icon: Icons.person_outline,
                validator: (v) => v!.isEmpty ? 'Requis' : null)),
              const SizedBox(width: 10),
              Expanded(child: _F(ctrl: _nom, label: 'Nom', icon: Icons.person_outline,
                validator: (v) => v!.isEmpty ? 'Requis' : null)),
            ]),

            const SizedBox(height: 12),
            _F(ctrl: _email, label: 'Email admin', icon: Icons.email_outlined,
              keyboard: TextInputType.emailAddress,
              validator: (v) => v!.isEmpty ? 'Requis' : !v.contains('@') ? 'Email invalide' : null),

            const SizedBox(height: 12),
            TextFormField(
              controller: _pwd, obscureText: !_showPwd,
              decoration: InputDecoration(
                labelText: 'Mot de passe',
                prefixIcon: const Icon(Icons.lock_outline, size: 20),
                suffixIcon: IconButton(
                  icon: Icon(_showPwd ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                  onPressed: () => setState(() => _showPwd = !_showPwd))),
              validator: (v) => v!.isEmpty ? 'Requis' : v.length < 6 ? 'Min. 6 caractères' : null),

            const SizedBox(height: 12),
            _F(ctrl: _pwdC, label: 'Confirmer mot de passe', icon: Icons.lock_outline, obscure: true,
              validator: (v) => v != _pwd.text ? 'Ne correspond pas' : null),

            const SizedBox(height: 20),

            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: auth.isLoading ? null : _creer,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D9E75),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: auth.isLoading
                ? const SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Créer et accéder au dashboard',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)))),

            const SizedBox(height: 40),
          ]))),
        ),
      ]),
    );
  }
}

class _SLabel extends StatelessWidget {
  final String t; const _SLabel(this.t);
  @override Widget build(BuildContext context) => Text(t,
    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: Color(0xFF888888)));
}

class _F extends StatelessWidget {
  final TextEditingController ctrl; final String label; final IconData icon;
  final TextInputType? keyboard; final bool obscure; final String? Function(String?)? validator;
  const _F({required this.ctrl, required this.label, required this.icon,
    this.keyboard, this.obscure = false, this.validator});
  @override Widget build(BuildContext context) => TextFormField(
    controller: ctrl, keyboardType: keyboard, obscureText: obscure,
    decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, size: 20)),
    validator: validator);
}