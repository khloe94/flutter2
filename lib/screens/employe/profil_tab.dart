import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';

class EmployeProfilTab extends StatelessWidget {
  const EmployeProfilTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
        backgroundColor: const Color(0xFFF4F6F9),
        body: ListView(children: [
          Container(
              decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0F6E56), Color(0xFF1D9E75)]),
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(26))),
              padding: EdgeInsets.fromLTRB(
                  24, MediaQuery.of(context).padding.top + 20, 24, 28),
              child: Column(children: [
                Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.white.withOpacity(0.5), width: 2)),
                    child: Center(
                        child: Text(user?.initials ?? 'E',
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)))),
                const SizedBox(height: 10),
                Text(user?.fullName ?? 'Employé',
                    style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                Text('Développeur · Informatique',
                    style: TextStyle(
                        fontSize: 13, color: Colors.white.withOpacity(0.75))),
                const SizedBox(height: 8),
                Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20)),
                    child: Text(user?.entrepriseNom ?? '',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white))),
              ])),
          const SizedBox(height: 14),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(children: [
                _Card(title: 'Informations', children: [
                  _Row('Matricule', 'EMP-2024-042'),
                  _Row('Email', user?.email ?? ''),
                  _Row('Téléphone', '+237 6XX XXX XXX'),
                  _Row('Site', 'Siège – Yaoundé'),
                  _Row('Embauche', '12 jan. 2024', isLast: true),
                ]),
                const SizedBox(height: 12),
                _Card(title: 'Paramètres', children: [
                  _ToggleRow(label: 'Notifications'),
                  _ToggleRow(label: 'Pointage hors ligne'),
                  const _ArrowRow(label: 'Changer mot de passe', isLast: true),
                ]),
                const SizedBox(height: 12),
                SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                        onPressed: () async {
                          await context.read<AuthProvider>().logout();
                          if (context.mounted) context.go('/login');
                        },
                        icon: const Icon(Icons.logout_rounded,
                            size: 18, color: Color(0xFFE24B4A)),
                        label: const Text('Se déconnecter',
                            style: TextStyle(
                                color: Color(0xFFE24B4A),
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                        style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: Color(0xFFE24B4A), width: .5),
                            backgroundColor: const Color(0xFFFCEBEB),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13))))),
                const SizedBox(height: 70),
              ])),
        ]));
  }
}

class _Card extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Card({required this.title, required this.children});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFEEEEEE), width: .5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title.toUpperCase(),
            style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: .8,
                color: Color(0xFF888888))),
        const SizedBox(height: 10),
        ...children
      ]));
}

class _Row extends StatelessWidget {
  final String label, value;
  final bool isLast;
  const _Row(this.label, this.value, {this.isLast = false});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(
                  bottom: BorderSide(color: Color(0xFFF0F0F0), width: .5))),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label,
            style: const TextStyle(fontSize: 13, color: Color(0xFF888888))),
        Text(value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ]));
}

class _ToggleRow extends StatefulWidget {
  final String label;
  const _ToggleRow({required this.label});
  @override
  State<_ToggleRow> createState() => _ToggleRowState();
}

class _ToggleRowState extends State<_ToggleRow> {
  bool _val = true;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: const BoxDecoration(
          border:
              Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: .5))),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(widget.label, style: const TextStyle(fontSize: 13)),
        Switch(
            value: _val,
            onChanged: (v) => setState(() => _val = v),
            activeColor: const Color(0xFF1D9E75)),
      ]));
}

class _ArrowRow extends StatelessWidget {
  final String label;
  final bool isLast;
  const _ArrowRow({required this.label, this.isLast = false});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(
                  bottom: BorderSide(color: Color(0xFFF0F0F0), width: .5))),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(fontSize: 13)),
        const Icon(Icons.chevron_right, size: 18, color: Color(0xFFAAAAAA)),
      ]));
}
