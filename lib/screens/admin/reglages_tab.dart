import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class Site {
  String nom, adresse;
  double lat, lng, rayon;
  Site(
      {required this.nom,
      required this.adresse,
      required this.lat,
      required this.lng,
      required this.rayon});
}

class Dept {
  String nom, description;
  Dept({required this.nom, required this.description});
}

class Horaire {
  String nom, debut, fin, jours;
  Horaire(
      {required this.nom,
      required this.debut,
      required this.fin,
      required this.jours});
}

class AdminReglagesTab extends StatefulWidget {
  const AdminReglagesTab({super.key});
  @override
  State<AdminReglagesTab> createState() => _State();
}

class _State extends State<AdminReglagesTab> {
  final _sites = [
    Site(
        nom: 'Siège – Yaoundé',
        adresse: 'Avenue Kennedy, Yaoundé',
        lat: 3.8680,
        lng: 11.5174,
        rayon: 100),
    Site(
        nom: 'Agence Douala',
        adresse: 'Rue de la Paix, Douala',
        lat: 4.0511,
        lng: 9.7679,
        rayon: 150),
    Site(
        nom: 'Terrain Bafoussam',
        adresse: 'Zone Industrielle, Bafoussam',
        lat: 5.4764,
        lng: 10.4191,
        rayon: 200),
  ];
  final _depts = [
    Dept(nom: 'Comptabilité', description: 'Gestion financière'),
    Dept(nom: 'Informatique', description: 'Systèmes et développement'),
    Dept(nom: 'RH', description: 'Ressources humaines'),
    Dept(nom: 'Commercial', description: 'Ventes et marketing'),
    Dept(nom: 'Logistique', description: 'Transport et stock'),
  ];
  final _horaires = [
    Horaire(
        nom: 'Horaire standard',
        debut: '08:00',
        fin: '17:00',
        jours: 'Lun–Ven'),
    Horaire(
        nom: 'Horaire terrain', debut: '07:00', fin: '15:00', jours: 'Lun–Sam'),
  ];

  void _ajouterSite() {
    final nomC = TextEditingController();
    final adrC = TextEditingController();
    final latC = TextEditingController();
    final lngC = TextEditingController();
    final rayC = TextEditingController(text: '100');
    final form = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 16, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
              child: Form(
                  key: form,
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                            child: Container(
                                width: 38,
                                height: 4,
                                decoration: BoxDecoration(
                                    color: const Color(0xFFDDDDDD),
                                    borderRadius: BorderRadius.circular(2)))),
                        const SizedBox(height: 16),
                        const Text('Nouveau site',
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 16),
                        _F(
                            ctrl: nomC,
                            label: 'Nom du site',
                            icon: Icons.business_outlined,
                            val: (v) => v!.isEmpty ? 'Requis' : null),
                        const SizedBox(height: 10),
                        _F(
                            ctrl: adrC,
                            label: 'Adresse',
                            icon: Icons.location_on_outlined),
                        const SizedBox(height: 10),
                        Row(children: [
                          Expanded(
                              child: _F(
                                  ctrl: latC,
                                  label: 'Latitude',
                                  icon: Icons.gps_fixed,
                                  keyboard: TextInputType.number)),
                          const SizedBox(width: 10),
                          Expanded(
                              child: _F(
                                  ctrl: lngC,
                                  label: 'Longitude',
                                  icon: Icons.gps_fixed,
                                  keyboard: TextInputType.number)),
                        ]),
                        const SizedBox(height: 10),
                        _F(
                            ctrl: rayC,
                            label: 'Rayon autorisé (m)',
                            icon: Icons.radar,
                            keyboard: TextInputType.number),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                            onPressed: () {
                              latC.text = '3.8680';
                              lngC.text = '11.5174';
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                  const SnackBar(
                                      content: Text('Position GPS utilisée'),
                                      backgroundColor: Color(0xFF1D9E75)));
                            },
                            icon: const Icon(Icons.my_location_rounded,
                                size: 18, color: Color(0xFF1D9E75)),
                            label: const Text('Utiliser ma position actuelle',
                                style: TextStyle(color: Color(0xFF1D9E75))),
                            style: OutlinedButton.styleFrom(
                                side:
                                    const BorderSide(color: Color(0xFF1D9E75)),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11)),
                                minimumSize: const Size(double.infinity, 44))),
                        const SizedBox(height: 18),
                        SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                                onPressed: () {
                                  if (!form.currentState!.validate()) return;
                                  setState(() => _sites.add(Site(
                                      nom: nomC.text,
                                      adresse: adrC.text,
                                      lat: double.tryParse(latC.text) ?? 0,
                                      lng: double.tryParse(lngC.text) ?? 0,
                                      rayon:
                                          double.tryParse(rayC.text) ?? 100)));
                                  Navigator.pop(ctx);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content:
                                              Text('Site "${nomC.text}" créé'),
                                          backgroundColor:
                                              const Color(0xFF1D9E75)));
                                },
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1D9E75),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 15),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(13))),
                                child: const Text('Enregistrer le site',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700)))),
                      ])))),
    );
  }

  void _ajouterDept() {
    final nomC = TextEditingController();
    final descC = TextEditingController();
    final form = GlobalKey<FormState>();
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
        builder: (ctx) => Padding(
            padding: EdgeInsets.fromLTRB(
                20, 16, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: Form(
                key: form,
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                          child: Container(
                              width: 38,
                              height: 4,
                              decoration: BoxDecoration(
                                  color: const Color(0xFFDDDDDD),
                                  borderRadius: BorderRadius.circular(2)))),
                      const SizedBox(height: 16),
                      const Text('Nouveau département',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 16),
                      _F(
                          ctrl: nomC,
                          label: 'Nom du département',
                          icon: Icons.grid_view_rounded,
                          val: (v) => v!.isEmpty ? 'Requis' : null),
                      const SizedBox(height: 10),
                      TextFormField(
                          controller: descC,
                          maxLines: 3,
                          decoration: const InputDecoration(
                              hintText: 'Description (optionnel)',
                              filled: true,
                              fillColor: Color(0xFFF8F8F8),
                              contentPadding: EdgeInsets.all(14))),
                      const SizedBox(height: 18),
                      SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                              onPressed: () {
                                if (!form.currentState!.validate()) return;
                                setState(() => _depts.add(Dept(
                                    nom: nomC.text,
                                    description: descC.text.isEmpty
                                        ? 'Nouveau département'
                                        : descC.text)));
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(
                                            'Département "${nomC.text}" créé'),
                                        backgroundColor:
                                            const Color(0xFF1D9E75)));
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1D9E75),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 15),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(13))),
                              child: const Text('Enregistrer',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700)))),
                    ]))));
  }

  void _ajouterHoraire() {
    final nomC = TextEditingController();
    final debC = TextEditingController(text: '08:00');
    final finC = TextEditingController(text: '17:00');
    String jours = 'Lun–Ven';
    final form = GlobalKey<FormState>();
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, setM) => Padding(
                padding: EdgeInsets.fromLTRB(
                    20, 16, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
                child: Form(
                    key: form,
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                              child: Container(
                                  width: 38,
                                  height: 4,
                                  decoration: BoxDecoration(
                                      color: const Color(0xFFDDDDDD),
                                      borderRadius: BorderRadius.circular(2)))),
                          const SizedBox(height: 16),
                          const Text('Nouvel horaire',
                              style: TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 16),
                          _F(
                              ctrl: nomC,
                              label: 'Nom de l\'horaire',
                              icon: Icons.schedule_outlined,
                              val: (v) => v!.isEmpty ? 'Requis' : null),
                          const SizedBox(height: 10),
                          Row(children: [
                            Expanded(
                                child: _F(
                                    ctrl: debC,
                                    label: 'Heure début',
                                    icon: Icons.login_rounded)),
                            const SizedBox(width: 10),
                            Expanded(
                                child: _F(
                                    ctrl: finC,
                                    label: 'Heure fin',
                                    icon: Icons.logout_rounded)),
                          ]),
                          const SizedBox(height: 10),
                          DropdownButtonFormField<String>(
                              value: jours,
                              decoration: const InputDecoration(
                                  labelText: 'Jours travaillés',
                                  prefixIcon: Icon(
                                      Icons.calendar_today_outlined,
                                      size: 20),
                                  filled: true,
                                  fillColor: Color(0xFFF8F8F8)),
                              items: [
                                'Lun–Ven',
                                'Lun–Sam',
                                'Lun–Dim',
                                'Mar–Sam'
                              ]
                                  .map((j) => DropdownMenuItem(
                                      value: j, child: Text(j)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setM(() => jours = v);
                              }),
                          const SizedBox(height: 18),
                          SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                  onPressed: () {
                                    if (!form.currentState!.validate()) return;
                                    setState(() => _horaires.add(Horaire(
                                        nom: nomC.text,
                                        debut: debC.text,
                                        fin: finC.text,
                                        jours: jours)));
                                    Navigator.pop(ctx);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                'Horaire "${nomC.text}" créé'),
                                            backgroundColor:
                                                const Color(0xFF1D9E75)));
                                  },
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF1D9E75),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 15),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(13))),
                                  child: const Text('Enregistrer',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700)))),
                        ])))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
          title: const Text('Configurations'), backgroundColor: Colors.white),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        _Section(
            icon: Icons.location_on_outlined,
            title: 'Sites de travail',
            count: '${_sites.length} sites',
            children: _sites
                .map((s) => _Item(
                    title: s.nom,
                    sub: 'Rayon ${s.rayon.round()} m · GPS défini',
                    onDelete: () => setState(() => _sites.remove(s))))
                .toList(),
            onAdd: _ajouterSite),
        const SizedBox(height: 12),
        _Section(
            icon: Icons.grid_view_rounded,
            title: 'Départements',
            count: '${_depts.length} dép.',
            children: [
              Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _depts
                      .map((d) => GestureDetector(
                          onTap: () => setState(() => _depts.remove(d)),
                          child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                  color: const Color(0xFFE1F5EE),
                                  borderRadius: BorderRadius.circular(20)),
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(d.nom,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF0F6E56))),
                                    const SizedBox(width: 5),
                                    const Icon(Icons.close,
                                        size: 12, color: Color(0xFF5DCAA5)),
                                  ]))))
                      .toList())
            ],
            onAdd: _ajouterDept),
        const SizedBox(height: 12),
        _Section(
            icon: Icons.schedule_outlined,
            title: 'Horaires de travail',
            count: '${_horaires.length} horaires',
            children: _horaires
                .map((h) => _Item(
                    title: h.nom,
                    sub: '${h.debut} – ${h.fin} · ${h.jours}',
                    onDelete: () => setState(() => _horaires.remove(h))))
                .toList(),
            onAdd: _ajouterHoraire),
        const SizedBox(height: 12),
        Container(
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEEEEEE), width: .5)),
            padding: const EdgeInsets.all(14),
            child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                    onPressed: () async {
                      await context.read<AuthProvider>().logout();
                      if (context.mounted) context.go('/login');
                    },
                    icon: const Icon(Icons.logout_rounded,
                        color: Color(0xFFE24B4A), size: 18),
                    label: const Text('Se déconnecter',
                        style: TextStyle(
                            color: Color(0xFFE24B4A),
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                            color: Color(0xFFE24B4A), width: .5),
                        backgroundColor: const Color(0xFFFCEBEB),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)))))),
        const SizedBox(height: 60),
      ]),
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String title, count;
  final List<Widget> children;
  final VoidCallback onAdd;
  const _Section(
      {required this.icon,
      required this.title,
      required this.count,
      required this.children,
      required this.onAdd});
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEEEEEE), width: .5)),
        child: Column(children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Row(children: [
                Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                        color: Color(0xFFE1F5EE), shape: BoxShape.circle),
                    child:
                        Icon(icon, size: 15, color: const Color(0xFF1D9E75))),
                const SizedBox(width: 10),
                Text(title,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600)),
                const Spacer(),
                Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                        color: const Color(0xFFE1F5EE),
                        borderRadius: BorderRadius.circular(20)),
                    child: Text(count,
                        style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F6E56)))),
              ])),
          const Divider(height: .5, color: Color(0xFFF0F0F0)),
          Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: children)),
          Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: GestureDetector(
                  onTap: onAdd,
                  child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFF1D9E75)),
                          borderRadius: BorderRadius.circular(10)),
                      child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_rounded,
                                size: 16, color: Color(0xFF1D9E75)),
                            SizedBox(width: 5),
                            Text('Ajouter',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1D9E75))),
                          ])))),
        ]),
      );
}

class _Item extends StatelessWidget {
  final String title, sub;
  final VoidCallback onDelete;
  const _Item({required this.title, required this.sub, required this.onDelete});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
            color: const Color(0xFFF4F6F9),
            borderRadius: BorderRadius.circular(10)),
        child: Row(children: [
          const Icon(Icons.drag_indicator_rounded,
              size: 16, color: Color(0xFFCCCCCC)),
          const SizedBox(width: 8),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w500)),
                Text(sub,
                    style: const TextStyle(
                        fontSize: 10, color: Color(0xFF888888))),
              ])),
          GestureDetector(
              onTap: onDelete,
              child: const Icon(Icons.delete_outline_rounded,
                  size: 18, color: Color(0xFFCCCCCC))),
        ]),
      );
}

class _F extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final TextInputType? keyboard;
  final String? Function(String?)? val;
  const _F(
      {required this.ctrl,
      required this.label,
      required this.icon,
      this.keyboard,
      this.val});
  @override
  Widget build(BuildContext context) => TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          filled: true,
          fillColor: const Color(0xFFF8F8F8)),
      validator: val);
}
