import 'package:flutter/material.dart';

class EmployeHistoriqueTab extends StatefulWidget {
  const EmployeHistoriqueTab({super.key});
  @override
  State<EmployeHistoriqueTab> createState() => _EmployeHistoriqueTabState();
}

class _EmployeHistoriqueTabState extends State<EmployeHistoriqueTab> {
  String _periode = 'Semaine';

  final List<Map<String, String>> _histo = [
    {
      'date': 'Lundi 31 mars',
      'arr': '08:01',
      'dep': '17:05',
      'statut': 'Présent'
    },
    {
      'date': 'Mardi 1 avr.',
      'arr': '08:00',
      'dep': '17:02',
      'statut': 'Présent'
    },
    {
      'date': 'Mercredi 2 avr.',
      'arr': '08:22',
      'dep': '17:00',
      'statut': 'Retard'
    },
    {
      'date': 'Jeudi 3 avr.',
      'arr': '--:--',
      'dep': '--:--',
      'statut': 'Absent'
    },
    {
      'date': 'Vendredi 4 avr.',
      'arr': '08:05',
      'dep': '17:10',
      'statut': 'Présent'
    },
  ];

  final List<Map<String, dynamic>> _bars = [
    {'j': 'L', 's': 'Présent', 'v': 1.0},
    {'j': 'M', 's': 'Présent', 'v': 1.0},
    {'j': 'M', 's': 'Retard', 'v': 0.6},
    {'j': 'J', 's': 'Absent', 'v': 0.15},
    {'j': 'V', 's': 'Présent', 'v': 1.0},
  ];

  Color _statutColor(String s) {
    if (s == 'Présent') return const Color(0xFF1D9E75);
    if (s == 'Retard') return const Color(0xFFBA7517);
    return const Color(0xFFE24B4A);
  }

  Color _statutBg(String s) {
    if (s == 'Présent') return const Color(0xFFE1F5EE);
    if (s == 'Retard') return const Color(0xFFFAEEDA);
    return const Color(0xFFFCEBEB);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Text('Mes statistiques'),
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: ['Semaine', 'Mois'].map((p) {
                  final sel = _periode == p;
                  return GestureDetector(
                    onTap: () => setState(() => _periode = p),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color:
                            sel ? const Color(0xFF1D9E75) : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(p,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: sel ? Colors.white : const Color(0xFF888888),
                          )),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // 4 stat cards
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _StatCard(
                  label: 'Présences',
                  value: '4',
                  sub: 'sur 5 jours',
                  color: const Color(0xFF1D9E75)),
              _StatCard(
                  label: 'Retards',
                  value: '1',
                  sub: '+22 min',
                  color: const Color(0xFFBA7517)),
              _StatCard(
                  label: 'Absences',
                  value: '1',
                  sub: 'non justifiée',
                  color: const Color(0xFFE24B4A)),
              _StatCard(
                  label: 'Ponctualité',
                  value: '80%',
                  sub: 'cette semaine',
                  color: const Color(0xFF1a1a1a)),
            ],
          ),
          const SizedBox(height: 14),

          // Graphique barres
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEEEEEE), width: 0.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Présences de la semaine',
                    style:
                        TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 14),
                SizedBox(
                  height: 90,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: _bars.map((b) {
                      final statut = b['s'] as String;
                      final val = b['v'] as double;
                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              height: 70 * val,
                              decoration: BoxDecoration(
                                color: _statutColor(statut),
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(5)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(b['j'] as String,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: _statutColor(statut),
                                )),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _Legende(color: const Color(0xFF1D9E75), label: 'Présent'),
                    const SizedBox(width: 14),
                    _Legende(color: const Color(0xFFBA7517), label: 'Retard'),
                    const SizedBox(width: 14),
                    _Legende(color: const Color(0xFFE24B4A), label: 'Absent'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Historique
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEEEEEE), width: 0.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Historique des pointages',
                    style:
                        TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                ...List.generate(_histo.length, (i) {
                  final h = _histo[i];
                  final isLast = i == _histo.length - 1;
                  final statut = h['statut']!;
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      border: isLast
                          ? null
                          : const Border(
                              bottom: BorderSide(
                                  color: Color(0xFFF0F0F0), width: 0.5)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _statutColor(statut),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(h['date']!,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500)),
                              Text(
                                statut == 'Absent'
                                    ? 'Aucun pointage'
                                    : '${h['arr']} → ${h['dep']}',
                                style: TextStyle(
                                    fontSize: 11, color: _statutColor(statut)),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _statutBg(statut),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(statut,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: _statutColor(statut),
                              )),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 70),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value, sub;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.sub,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
          Text(value,
              style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w700, color: color)),
          Text(sub,
              style: const TextStyle(fontSize: 10, color: Color(0xFF888888))),
        ],
      ),
    );
  }
}

class _Legende extends StatelessWidget {
  final Color color;
  final String label;
  const _Legende({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(fontSize: 10, color: Color(0xFF888888))),
      ],
    );
  }
}
