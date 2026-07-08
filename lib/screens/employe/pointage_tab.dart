import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';

class EmployePointageTab extends StatefulWidget {
  const EmployePointageTab({super.key});

  @override
  State<EmployePointageTab> createState() => _EmployePointageTabState();
}

class _EmployePointageTabState extends State<EmployePointageTab> {
  Map<String, dynamic>? _pointageJour;
  bool _loading = false;
  bool _pointageEnCours = false;

  @override
  void initState() {
    super.initState();
    _chargerHistorique();
  }

  Future<void> _chargerHistorique() async {
    try {
      // ✅ FIX LIGNE 15 (typage forcé propre)
      final Map<String, dynamic> data =
          await ApiService.getMonHistorique() as Map<String, dynamic>;

      final List pointages = (data['pointages'] ?? []) as List;

      if (pointages.isNotEmpty) {
        final Map<String, dynamic> dernierPointage =
            pointages.first as Map<String, dynamic>;

        final String dateStr =
            (dernierPointage['date'] ?? dernierPointage['createdAt'] ?? '')
                .toString();

        final DateTime? datePointage = DateTime.tryParse(dateStr);

        final DateTime aujourd = DateTime.now();

        if (datePointage != null &&
            datePointage.year == aujourd.year &&
            datePointage.month == aujourd.month &&
            datePointage.day == aujourd.day) {
          setState(() {
            _pointageJour = dernierPointage;
          });
        }
      }
    } catch (e) {
      debugPrint('Erreur lors du chargement de l\'historique : $e');
    }
  }

  Future<void> _pointer() async {
    final user = context.read<AuthProvider>().user;

    if (user?.siteId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Aucun site assigné à votre compte. Contactez votre admin.'),
          backgroundColor: Color(0xFFE24B4A),
        ),
      );
      return;
    }

    setState(() => _pointageEnCours = true);

    try {
      final data = await ApiService.pointer(
        siteId: user!.siteId!,
        type: 'gps',
      );

      setState(() {
        _pointageJour = data['pointage'];
        _pointageEnCours = false;
      });

      final action = data['action'] as String;
      final msg = data['message'] as String;

      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        builder: (_) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDDDDD),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: action == 'arrivee'
                      ? const Color(0xFFE1F5EE)
                      : const Color(0xFFFAEEDA),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  action == 'arrivee'
                      ? Icons.login_rounded
                      : Icons.logout_rounded,
                  size: 30,
                  color: action == 'arrivee'
                      ? const Color(0xFF1D9E75)
                      : const Color(0xFFBA7517),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                action == 'arrivee'
                    ? 'Arrivée enregistrée'
                    : 'Départ enregistré',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                msg,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13, color: Color(0xFF888888)),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      setState(() => _pointageEnCours = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur de connexion. Vérifiez votre internet.'),
          backgroundColor: Color(0xFFE24B4A),
        ),
      );
    }
  }

  bool get _aPointe => _pointageJour != null;
  bool get _aFini =>
      _pointageJour != null && _pointageJour!['heureSortie'] != null;

  String get _heureArrivee => _pointageJour?['heureEntree'] ?? '--:--';
  String get _heureSortie => _pointageJour?['heureSortie'] ?? '--:--';

  String get _heuresTravaillees {
    final h = _pointageJour?['heuresTravaillees'];
    if (h == null) return '--';
    return '${h}h';
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 130,
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: const Color(0xFF1D9E75),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0F6E56), Color(0xFF1D9E75)],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(18, 52, 18, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bonjour, ${user?.prenom ?? 'Employé'}',
                            style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: Colors.white),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            user?.siteNom ?? 'Site non assigné',
                            style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                                fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 200),
          ),
        ],
      ),
    );
  }
}

class _HBox extends StatelessWidget {
  final String label, value;
  final Color color;

  const _HBox(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F6F9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(label,
                  style:
                      const TextStyle(fontSize: 10, color: Color(0xFF888888))),
              const SizedBox(height: 4),
              Text(value,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: color)),
            ],
          ),
        ),
      );
}