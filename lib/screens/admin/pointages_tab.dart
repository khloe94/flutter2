import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AdminPointagesTab extends StatefulWidget {
  const AdminPointagesTab({super.key});
  @override State<AdminPointagesTab> createState() => _AdminPointagesTabState();
}

class _AdminPointagesTabState extends State<AdminPointagesTab> {
  String _filtre = 'Tous';
  final _filtres = ['Tous', 'Présents', 'Retards', 'Absents'];
  List<dynamic> _pointages = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() { super.initState(); _charger(); }

  Future<void> _charger() async {
    if (!mounted) return;
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.getPointagesAujourdhui();
      if (mounted) {
        setState(() { _pointages = data['pointages'] ?? []; _loading = false; });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Erreur de chargement'; _loading = false; });
    }
  }

  List<dynamic> get _filtered {
    if (_filtre == 'Tous') return _pointages;
    return _pointages.where((p) {
      final s = p['statut'] as String? ?? '';
      if (_filtre == 'Présents') return s == 'present';
      if (_filtre == 'Retards') return s == 'retard';
      return s == 'absent';
    }).toList();
  }

  String _statutLabel(String s) {
    if (s == 'present') return 'Présent';
    if (s == 'retard') return 'Retard';
    if (s == 'absent') return 'Absent';
    return s;
  }

  Color _statutColor(String s) {
    if (s == 'present') return const Color(0xFF1D9E75);
    if (s == 'retard') return const Color(0xFFBA7517);
    return const Color(0xFFE24B4A);
  }

  Color _statutBg(String s) {
    if (s == 'present') return const Color(0xFFE1F5EE);
    if (s == 'retard') return const Color(0xFFFAEEDA);
    return const Color(0xFFFCEBEB);
  }

  String _initials(String nom) {
    final parts = nom.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return nom.isNotEmpty ? nom[0].toUpperCase() : '?';
  }

  void _saisieManuelle() {
    final empId = TextEditingController();
    TimeOfDay arrTime = const TimeOfDay(hour: 8, minute: 0);
    TimeOfDay depTime = const TimeOfDay(hour: 17, minute: 0);

    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setM) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Center(child: Container(width: 38, height: 4, margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(color: const Color(0xFFDDDDDD), borderRadius: BorderRadius.circular(2)))),
          const Text('Saisie manuelle', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Enregistrer un pointage manuellement', style: TextStyle(fontSize: 13, color: Color(0xFF888888))),
          const SizedBox(height: 18),
          TextFormField(controller: empId,
            decoration: const InputDecoration(labelText: "ID de l'employé",
              prefixIcon: Icon(Icons.person_outline, size: 20))),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: GestureDetector(
              onTap: () async {
                final t = await showTimePicker(context: ctx, initialTime: arrTime);
                if (t != null) setM(() => arrTime = t);
              },
              child: Container(padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFFE1F5EE), borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF1D9E75))),
                child: Row(children: [const Icon(Icons.login_rounded, size: 18, color: Color(0xFF1D9E75)),
                  const SizedBox(width: 8),
                  Text(arrTime.format(ctx), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1D9E75)))])))),
            const SizedBox(width: 12),
            Expanded(child: GestureDetector(
              onTap: () async {
                final t = await showTimePicker(context: ctx, initialTime: depTime);
                if (t != null) setM(() => depTime = t);
              },
              child: Container(padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFFF8F8F8), borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFDDDDDD))),
                child: Row(children: [const Icon(Icons.logout_rounded, size: 18, color: Color(0xFF888888)),
                  const SizedBox(width: 8),
                  Text(depTime.format(ctx), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))])))),
          ]),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () async {
              if (empId.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("L'ID est requis")));
                return;
              }
              try {
                // CORRECTION ICI : On passe un objet Map unique
                await ApiService.saisieManuelle({
                  'employeId': empId.text.trim(),
                  'date': DateTime.now().toIso8601String().split('T')[0],
                  'heureEntree': '${arrTime.hour.toString().padLeft(2,'0')}:${arrTime.minute.toString().padLeft(2,'0')}',
                  'heureSortie': '${depTime.hour.toString().padLeft(2,'0')}:${depTime.minute.toString().padLeft(2,'0')}',
                });
                
                if (!mounted) return;
                Navigator.pop(ctx);
                _charger();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Pointage manuel enregistré'), backgroundColor: Color(0xFF1D9E75)));
              } on ApiException catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(e.message), backgroundColor: const Color(0xFFE24B4A)));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D9E75),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
            child: const Text('Enregistrer', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)))),
        ]))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Text('Pointages du jour'), backgroundColor: Colors.white, automaticallyImplyLeading: false,
        actions: [TextButton.icon(onPressed: _saisieManuelle,
          icon: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF1D9E75)),
          label: const Text('Saisie manuelle', style: TextStyle(color: Color(0xFF1D9E75), fontSize: 12)))]),
      body: _loading
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF1D9E75)))
        : _error != null
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(_error!, style: const TextStyle(color: Color(0xFF888888))),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _charger,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D9E75)),
                child: const Text('Réessayer', style: TextStyle(color: Colors.white))),
            ]))
          : Column(children: [
              Container(color: Colors.white, padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                child: SingleChildScrollView(scrollDirection: Axis.horizontal,
                  child: Row(children: _filtres.map((f) {
                    final sel = _filtre == f;
                    return GestureDetector(onTap: () => setState(() => _filtre = f),
                      child: Container(margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                        decoration: BoxDecoration(
                          color: sel ? const Color(0xFF1D9E75) : const Color(0xFFF4F6F9),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: sel ? const Color(0xFF1D9E75) : const Color(0xFFDDDDDD), width: 0.5)),
                        child: Text(f, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500,
                          color: sel ? Colors.white : const Color(0xFF555555)))));
                  }).toList()))),
              Expanded(child: RefreshIndicator(
                onRefresh: _charger,
                color: const Color(0xFF1D9E75),
                child: _filtered.isEmpty
                  ? const Center(child: Text('Aucun pointage', style: TextStyle(color: Color(0xFF888888))))
                  : ListView.separated(
                    padding: const EdgeInsets.all(14),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final p = _filtered[i];
                      final emp = p['employe'] ?? {};
                      final nomComplet = '${emp['prenom'] ?? ''} ${emp['nom'] ?? ''}'.trim();
                      final statut = p['statut'] as String? ?? 'present';
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFEEEEEE), width: 0.5)),
                        child: Row(children: [
                          Container(width: 42, height: 42,
                            decoration: const BoxDecoration(color: Color(0xFFE1F5EE), shape: BoxShape.circle),
                            child: Center(child: Text(_initials(nomComplet),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF0F6E56))))),
                          const SizedBox(width: 12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(nomComplet.isEmpty ? 'Employé' : nomComplet,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                            Text(emp['matricule'] ?? '', style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
                            const SizedBox(height: 3),
                            Row(children: [
                              const Icon(Icons.login_rounded, size: 12, color: Color(0xFF888888)), const SizedBox(width: 3),
                              Text(p['heureEntree'] ?? '--:--', style: const TextStyle(fontSize: 11, color: Color(0xFF555555))),
                              const SizedBox(width: 8),
                              const Icon(Icons.logout_rounded, size: 12, color: Color(0xFF888888)), const SizedBox(width: 3),
                              Text(p['heureSortie'] ?? '--:--', style: const TextStyle(fontSize: 11, color: Color(0xFF555555))),
                            ]),
                          ])),
                          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: _statutBg(statut), borderRadius: BorderRadius.circular(20)),
                            child: Text(_statutLabel(statut),
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: _statutColor(statut)))),
                        ]));
                    }))),
            ]));
  }
}