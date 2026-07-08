import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AdminEmployesTab extends StatefulWidget {
  const AdminEmployesTab({super.key});
  @override State<AdminEmployesTab> createState() => _AdminEmployesTabState();
}

class _AdminEmployesTabState extends State<AdminEmployesTab> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  List<dynamic> _employes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() { super.initState(); _charger(); }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  Future<void> _charger() async {
    if (!mounted) return;
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.getEmployes(search: _query.isEmpty ? null : _query);
      if (mounted) {
        setState(() { _employes = data['employes'] ?? []; _loading = false; });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Erreur de chargement'; _loading = false; });
    }
  }

  String _initials(String nom) {
    final parts = nom.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return nom.isNotEmpty ? nom[0].toUpperCase() : '?';
  }

  void _confirmerSuppression(Map<String, dynamic> employe) {
    final nomComplet = '${employe['prenom'] ?? ''} ${employe['nom'] ?? ''}'.trim();
    showDialog(context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Supprimer l\'employé', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Voulez-vous vraiment supprimer $nomComplet ?', style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 8),
          Container(padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFFCEBEB), borderRadius: BorderRadius.circular(8)),
            child: const Row(children: [
              Icon(Icons.warning_amber_rounded, color: Color(0xFFE24B4A), size: 16), SizedBox(width: 8),
              Expanded(child: Text('Cette action est irréversible.', style: TextStyle(fontSize: 12, color: Color(0xFFE24B4A)))),
            ])),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler', style: TextStyle(color: Color(0xFF888888)))),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                // CORRECTION LIGNE 65 : ID sécurisé
                await ApiService.supprimerEmploye(employe['_id']?.toString() ?? '');
                _charger();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('$nomComplet supprimé'), backgroundColor: const Color(0xFFE24B4A)));
                }
              } on ApiException catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(e.message), backgroundColor: const Color(0xFFE24B4A)));
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE24B4A),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: const Text('Supprimer', style: TextStyle(color: Colors.white))),
        ]));
  }

  void _ajouterEmploye() {
    final nomCtrl = TextEditingController();
    final prenomCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final mdpCtrl = TextEditingController();

    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setM) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Center(child: Container(width: 38, height: 4, margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(color: const Color(0xFFDDDDDD), borderRadius: BorderRadius.circular(2)))),
          const Text('Ajouter un employé', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: TextField(controller: prenomCtrl,
              decoration: const InputDecoration(labelText: 'Prénom', prefixIcon: Icon(Icons.person_outline_rounded, size: 20)))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: nomCtrl,
              decoration: const InputDecoration(labelText: 'Nom', prefixIcon: Icon(Icons.person_outline_rounded, size: 20)))),
          ]),
          const SizedBox(height: 10),
          TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined, size: 20))),
          const SizedBox(height: 10),
          TextField(controller: mdpCtrl, obscureText: true,
            decoration: const InputDecoration(labelText: 'Mot de passe provisoire', prefixIcon: Icon(Icons.lock_outline, size: 20))),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () async {
              if (nomCtrl.text.isEmpty || emailCtrl.text.isEmpty || mdpCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Champs obligatoires manquants')));
                return;
              }
              try {
                await ApiService.creerEmploye({
                  'nom': nomCtrl.text.trim(),
                  'prenom': prenomCtrl.text.trim(),
                  'email': emailCtrl.text.trim(),
                  'motDePasse': mdpCtrl.text,
                });
                // CORRECTION LIGNE 83 : Vérification "mounted" avant de fermer
                if (!mounted) return;
                Navigator.pop(context);
                _charger();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Employé ajouté avec succès'), backgroundColor: Color(0xFF1D9E75)));
              } on ApiException catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(e.message), backgroundColor: const Color(0xFFE24B4A)));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D9E75),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
            child: const Text("Ajouter l'employé",
              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)))),
        ]))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(title: const Text('Employés'), backgroundColor: Colors.white, automaticallyImplyLeading: false,
        actions: [TextButton.icon(onPressed: _ajouterEmploye,
          icon: const Icon(Icons.person_add_outlined, size: 18, color: Color(0xFF1D9E75)),
          label: const Text('Ajouter', style: TextStyle(color: Color(0xFF1D9E75), fontSize: 13)))]),
      body: Column(children: [
        Container(color: Colors.white, padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
          child: TextField(controller: _searchCtrl,
            onChanged: (v) { setState(() => _query = v); _charger(); },
            decoration: InputDecoration(hintText: 'Rechercher un employé…',
              prefixIcon: const Icon(Icons.search, size: 20), filled: true,
              fillColor: const Color(0xFFF4F6F9),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 10)))),
        if (_loading)
          const Expanded(child: Center(child: CircularProgressIndicator(color: Color(0xFF1D9E75))))
        else if (_error != null)
          Expanded(child: Center(child: Text(_error!, style: const TextStyle(color: Color(0xFF888888)))))
        else
          Expanded(child: RefreshIndicator(
            onRefresh: _charger,
            color: const Color(0xFF1D9E75),
            child: _employes.isEmpty
              ? const Center(child: Text('Aucun employé trouvé', style: TextStyle(color: Color(0xFF888888))))
              : ListView.separated(
                padding: const EdgeInsets.all(14),
                itemCount: _employes.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final e = _employes[i];
                  final nomComplet = '${e['prenom'] ?? ''} ${e['nom'] ?? ''}'.trim();
                  final actif = e['statut'] == 'actif';
                  
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFEEEEEE), width: 0.5)),
                    child: Row(children: [
                      Container(width: 44, height: 44,
                        decoration: const BoxDecoration(color: Color(0xFFE1F5EE), shape: BoxShape.circle),
                        child: Center(child: Text(_initials(nomComplet),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF0F6E56))))),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(nomComplet.isEmpty ? 'Employé' : nomComplet,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        // CORRECTION LIGNE 242 : Affichage robuste Poste/Département
                        Text('${e['poste'] is Map ? e['poste']['nom'] : (e['poste'] ?? 'Employé')} · ${e['departement'] is Map ? e['departement']['nom'] : (e['departement'] ?? '')}',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
                        Text(e['matricule'] ?? '', style: const TextStyle(fontSize: 10, color: Color(0xFFAAAAAA))),
                      ])),
                      GestureDetector(
                        onTap: () => _confirmerSuppression(e),
                        child: Container(padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: const Color(0xFFFCEBEB), borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFE24B4A)))),
                      const SizedBox(width: 8),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: actif ? const Color(0xFFE1F5EE) : const Color(0xFFF0F0F0),
                          borderRadius: BorderRadius.circular(20)),
                        child: Text(actif ? 'Actif' : 'Inactif',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                            color: actif ? const Color(0xFF0F6E56) : const Color(0xFF888888)))),
                    ]));
                }))),
      ]));
  }
}