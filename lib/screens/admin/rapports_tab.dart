import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AdminRapportsTab extends StatefulWidget {
  const AdminRapportsTab({super.key});
  @override State<AdminRapportsTab> createState() => _AdminRapportsTabState();
}

class _AdminRapportsTabState extends State<AdminRapportsTab> {
  String _periode = 'semaine';
  String _site = 'Tous les sites';
  String _dept = 'Tous les dép.';
  
  Map<String, dynamic>? _stats;
  List<dynamic> _topDepts = [];
  List<dynamic> _barLabels = [];
  List<dynamic> _barValeurs = [];
  
  bool _loading = true;
  String? _error;

  final _periodes = [('semaine', 'Semaine'), ('mois', 'Mois'), ('annee', 'Année')];
  final _sites = ['Tous les sites', 'Siège – Yaoundé', 'Agence Douala', 'Terrain Bafoussam'];
  final _depts = ['Tous les dép.', 'Comptabilité', 'Informatique', 'RH', 'Commercial', 'Logistique'];

  @override void initState() { super.initState(); _charger(); }

  Future<void> _charger() async {
    if (!mounted) return;
    setState(() { _loading = true; _error = null; });
    
    try {
      final resStats = await ApiService.getStats(periode: _periode);
      final resTop = await ApiService.getTopDepts(); // ✅ CORRIGÉ ICI
      final resEvol = await ApiService.getEvolution(periode: _periode);
      
      if (mounted) {
        setState(() {
          if (resStats != null && resStats is Map && resStats['stats'] is Map) {
            _stats = Map<String, dynamic>.from(resStats['stats']);
          } else {
            _stats = null; 
          }

          if (resTop != null && resTop is Map && resTop['top'] is List) {
            _topDepts = List<dynamic>.from(resTop['top']);
          } else {
            _topDepts = [];
          }

          if (resEvol != null && resEvol is Map) {
            _barLabels = (resEvol['labels'] is List) ? List<dynamic>.from(resEvol['labels']) : [];
            _barValeurs = (resEvol['valeurs'] is List) ? List<dynamic>.from(resEvol['valeurs']) : [];
          } else {
            _barLabels = [];
            _barValeurs = [];
          }

          _loading = false;
        });
      }
    } catch (e) {
      debugPrint("ERREUR DASHBOARD: $e");
      if (mounted) {
        setState(() {
          _error = "Données indisponibles";
          _loading = false;
        });
      }
    }
  }

  void _ouvrirFiltres() {
    String ts = _site, td = _dept;
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setM) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Center(child: Container(width: 38, height: 4, margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(color: const Color(0xFFDDDDDD), borderRadius: BorderRadius.circular(2)))),
          const Text('Filtres', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          const Text('SITE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: Color(0xFF888888))),
          const SizedBox(height: 7),
          DropdownButtonFormField<String>(value: ts,
            decoration: const InputDecoration(filled: true, fillColor: Color(0xFFF8F8F8),
              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 13)),
            items: _sites.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(),
            onChanged: (v) { if (v != null) setM(() => ts = v); }),
          const SizedBox(height: 14),
          const Text('DÉPARTEMENT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: Color(0xFF888888))),
          const SizedBox(height: 7),
          DropdownButtonFormField<String>(value: td,
            decoration: const InputDecoration(filled: true, fillColor: Color(0xFFF8F8F8),
              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 13)),
            items: _depts.map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 13)))).toList(),
            onChanged: (v) { if (v != null) setM(() => td = v); }),
          const SizedBox(height: 22),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () { setState(() { _site = ts; _dept = td; }); Navigator.pop(ctx); _charger(); },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D9E75),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
            child: const Text('Appliquer', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)))),
        ]))));
  }

  void _ouvrirExport() {
    showModalBottomSheet(context: context, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 40), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Center(child: Container(width: 38, height: 4, margin: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: const Color(0xFFDDDDDD), borderRadius: BorderRadius.circular(2)))),
        const Text('Exporter le rapport', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 18),
        _eOpt(ctx, Icons.picture_as_pdf_outlined, 'Exporter en PDF', const Color(0xFFE24B4A)),
        const SizedBox(height: 10),
        _eOpt(ctx, Icons.table_chart_outlined, 'Exporter en Excel (.xlsx)', const Color(0xFF1D9E75)),
        const SizedBox(height: 10),
        _eOpt(ctx, Icons.share_outlined, 'Partager le rapport', const Color(0xFF3f51b5)),
      ])));
  }

  Widget _eOpt(BuildContext ctx, IconData icon, String label, Color color) =>
    GestureDetector(
      onTap: () {
        Navigator.pop(ctx);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$label en cours…'), backgroundColor: const Color(0xFF1D9E75)));
      },
      child: Container(padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFFF8F8F8), borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFFEEEEEE), width: 0.5)),
        child: Row(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20)),
          const SizedBox(width: 14),
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          const Spacer(), const Icon(Icons.chevron_right, color: Color(0xFFAAAAAA)),
        ])),
    );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(title: const Text('Rapports', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)), 
        backgroundColor: Colors.white, elevation: 0, automaticallyImplyLeading: false,
        actions: [
          IconButton(icon: const Icon(Icons.filter_list_rounded, color: Color(0xFF1D9E75)), onPressed: _ouvrirFiltres),
          IconButton(icon: const Icon(Icons.upload_outlined, color: Color(0xFF1D9E75)), onPressed: _ouvrirExport),
        ]),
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
          : RefreshIndicator(
              onRefresh: _charger,
              color: const Color(0xFF1D9E75),
              child: ListView(padding: const EdgeInsets.all(14), children: [
                GridView.count(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10,
                  childAspectRatio: 1.6, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _BCard(label: 'Présences', value: '${_stats?['presences'] ?? 0}', color: const Color(0xFF1D9E75)),
                    _BCard(label: 'Absences', value: '${_stats?['absences'] ?? 0}', color: const Color(0xFFE24B4A)),
                    _BCard(label: 'Retards', value: '${_stats?['retards'] ?? 0}', color: const Color(0xFFBA7517)),
                    _BCard(label: 'Ponctualité', value: '${_stats?['ponctualite'] ?? 0}%', color: const Color(0xFF1a1a1a)),
                  ]),
              ])),
    );
  }
}

class _BCard extends StatelessWidget {
  final String label, value; final Color color;
  const _BCard({required this.label, required this.value, required this.color});
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFEEEEEE), width: 0.5)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
      Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
    ]));
}