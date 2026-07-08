import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';

class AdminHomeTab extends StatefulWidget {
  const AdminHomeTab({super.key});
  @override State<AdminHomeTab> createState() => _AdminHomeTabState();
}

class _AdminHomeTabState extends State<AdminHomeTab> {
  Map<String, dynamic>? _stats;
  List<dynamic> _alertes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    setState(() { _loading = true; _error = null; });
    try {
      final stats = await ApiService.getStats(periode: 'semaine');
      final alertes = await ApiService.getAlertes();
      setState(() {
        _stats = stats['stats'];
        _alertes = alertes['alertes'] ?? [];
        _loading = false;
      });
    } on ApiException catch (e) {
      setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      setState(() { _error = 'Erreur de chargement'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final now = DateTime.now();
    const jours = ['Lun','Mar','Mer','Jeu','Ven','Sam','Dim'];
    const mois = ['jan.','fév.','mar.','avr.','mai','juin','juil.','août','sep.','oct.','nov.','déc.'];
    final dateStr = '${jours[now.weekday-1]}. ${now.day} ${mois[now.month-1]} ${now.year}';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      body: RefreshIndicator(
        onRefresh: _charger,
        color: const Color(0xFF1D9E75),
        child: CustomScrollView(slivers: [
          SliverAppBar(
            expandedHeight: 130, pinned: true, automaticallyImplyLeading: false,
            backgroundColor: const Color(0xFF1D9E75),
            flexibleSpace: FlexibleSpaceBar(background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [Color(0xFF0F6E56), Color(0xFF1D9E75)])),
              padding: const EdgeInsets.fromLTRB(18, 52, 18, 14),
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Bonjour, ${user?.prenom ?? 'Admin'} 👋',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                  const SizedBox(height: 3),
                  Text(dateStr, style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.72))),
                ])),
                Container(width: 40, height: 40,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.5)),
                  child: Center(child: Text(user?.initials ?? 'AD',
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)))),
              ])))),

          if (_loading)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: Color(0xFF1D9E75))))
          else if (_error != null)
            SliverFillRemaining(child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.wifi_off_rounded, size: 48, color: Color(0xFFAAAAAA)),
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Color(0xFF888888))),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _charger,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D9E75)),
                child: const Text('Réessayer', style: TextStyle(color: Colors.white))),
            ])))
          else
            SliverPadding(
              padding: const EdgeInsets.all(14),
              sliver: SliverList(delegate: SliverChildListDelegate([
                // Stat cards
                GridView.count(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10,
                  childAspectRatio: 1.55, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _StatCard(label: "Présents aujourd'hui",
                      value: '${_stats?['presentsJour'] ?? 0}',
                      sub: 'sur ${_stats?['totalEmployes'] ?? 0} employés',
                      color: const Color(0xFF1D9E75)),
                    _StatCard(label: 'Absences du jour',
                      value: '${_stats?['absentsJour'] ?? 0}',
                      sub: 'employés absents',
                      color: const Color(0xFFE24B4A)),
                    _StatCard(label: 'Retards du jour',
                      value: '${_stats?['retardsJour'] ?? 0}',
                      sub: 'arrivées tardives',
                      color: const Color(0xFFBA7517)),
                    _StatCard(label: 'Taux de présence',
                      value: '${_stats?['tauxPresenceJour'] ?? 0}%',
                      sub: 'ce jour',
                      color: const Color(0xFF1a1a1a)),
                  ]),
                const SizedBox(height: 14),

                // Alertes
                _SCard(title: 'Alertes récentes', child: _alertes.isEmpty
                  ? const Padding(padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('Aucune alerte aujourd\'hui',
                        style: TextStyle(fontSize: 13, color: Color(0xFF888888))))
                  : Column(children: _alertes.take(5).map((a) {
                    final type = a['type'] as String;
                    Color bc, bg;
                    if (type == 'absence') { bc = const Color(0xFFE24B4A); bg = const Color(0xFFFCEBEB); }
                    else { bc = const Color(0xFFBA7517); bg = const Color(0xFFFAEEDA); }
                    final badge = type == 'absence' ? 'Absent' : 'Retard';
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: 0.5))),
                      child: Row(children: [
                        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
                          child: Text(badge, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: bc))),
                        const SizedBox(width: 10),
                        Expanded(child: Text(a['message'] ?? '',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF555555)))),
                      ]));
                  }).toList())),
                const SizedBox(height: 70),
              ]))),
        ])));
  }
}

class _StatCard extends StatelessWidget {
  final String label, value, sub; final Color color;
  const _StatCard({required this.label, required this.value, required this.sub, required this.color});
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFEEEEEE), width: 0.5)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
      Text(value, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: color)),
      Text(sub, style: const TextStyle(fontSize: 10, color: Color(0xFF888888))),
    ]));
}

class _SCard extends StatelessWidget {
  final String title; final Widget child;
  const _SCard({required this.title, required this.child});
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFEEEEEE), width: 0.5)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      child,
    ]));
}