import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _page = 0;

  Future<void> _markSeen() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('is_first_launch', false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _ctrl,
            onPageChanged: (i) => setState(() => _page = i),
            children: const [_Slide0(), _Slide1(), _Slide2()],
          ),
          if (_page < 2)
            Positioned(
              top: 52,
              right: 24,
              child: GestureDetector(
                onTap: () => _ctrl.jumpToPage(2),
                child: Text('Passer',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.65), fontSize: 14)),
              ),
            ),
          Positioned(
            bottom: 36,
            left: 24,
            right: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                      3,
                      (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _page ? 20 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: i == _page
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.35),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          )),
                ),
                const SizedBox(height: 20),
                if (_page < 2)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _ctrl.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text('Suivant',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _page == 0
                                  ? const Color(0xFF0F6E56)
                                  : const Color(0xFF0f3460))),
                    ),
                  )
                else ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await _markSeen();
                        if (mounted) context.go('/creer-entreprise');
                      },
                      icon: const Icon(Icons.business_outlined,
                          color: Color(0xFF4a2c8a)),
                      label: const Text('Créer mon entreprise',
                          style: TextStyle(
                              color: Color(0xFF4a2c8a),
                              fontSize: 15,
                              fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14))),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await _markSeen();
                        if (mounted) context.go('/login');
                      },
                      icon: const Icon(Icons.person_outline_rounded,
                          color: Colors.white),
                      label: const Text('Se connecter comme employé',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(
                          side: BorderSide(
                              color: Colors.white.withOpacity(0.5), width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14))),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }
}

class _Slide extends StatelessWidget {
  final List<Color> colors;
  final Widget icon;
  final String title, subtitle;
  final Widget? extra;
  const _Slide(
      {required this.colors,
      required this.icon,
      required this.title,
      required this.subtitle,
      this.extra});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors)),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(34)),
                  child: Center(child: icon)),
              const SizedBox(height: 32),
              Text(title,
                  style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -.5),
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Text(subtitle,
                  style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.78),
                      height: 1.55),
                  textAlign: TextAlign.center),
              if (extra != null) ...[const SizedBox(height: 24), extra!],
              const SizedBox(height: 140),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slide0 extends StatelessWidget {
  const _Slide0();
  @override
  Widget build(BuildContext context) => _Slide(
        colors: const [Color(0xFF0F6E56), Color(0xFF1D9E75), Color(0xFF5DCAA5)],
        icon: const Icon(Icons.access_time_rounded,
            size: 68, color: Colors.white),
        title: 'Bienvenue sur Pointage',
        subtitle:
            'Gérez les présences de votre équipe simplement, où que vous soyez.',
      );
}

class _Slide1 extends StatelessWidget {
  const _Slide1();
  @override
  Widget build(BuildContext context) => _Slide(
        colors: const [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xFF0f3460)],
        icon: const Icon(Icons.qr_code_scanner_rounded,
            size: 68, color: Color(0xFF5DCAA5)),
        title: 'Pointage en 1 seconde',
        subtitle:
            'Scannez le QR code affiché à l\'entrée. Fonctionne même sans internet.',
        extra: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: ['GPS', 'QR Code', 'Hors ligne']
                .map((e) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.18), width: 0.5)),
                    child: Text(e,
                        style: const TextStyle(
                            color: Color(0xFF5DCAA5),
                            fontSize: 12,
                            fontWeight: FontWeight.w600))))
                .toList()),
      );
}

class _Slide2 extends StatelessWidget {
  const _Slide2();
  @override
  Widget build(BuildContext context) => _Slide(
        colors: const [Color(0xFF2d1b69), Color(0xFF4a2c8a), Color(0xFF7c4dbb)],
        icon:
            const Icon(Icons.bar_chart_rounded, size: 68, color: Colors.white),
        title: 'Rapports intelligents',
        subtitle:
            'Présences, retards, absences. Filtrez par site, département, période. Exportable.',
        extra: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: Colors.white.withOpacity(0.15), width: 0.5)),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Taux de présence',
                  style: TextStyle(
                      fontSize: 12, color: Colors.white.withOpacity(0.6))),
              const Text('+3% ce mois',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFa78bfa))),
            ]),
            const SizedBox(height: 8),
            ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                    value: .87,
                    backgroundColor: Colors.white.withOpacity(0.1),
                    color: const Color(0xFFa78bfa),
                    minHeight: 6)),
            const SizedBox(height: 4),
            const Align(
                alignment: Alignment.centerRight,
                child: Text('87%',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white))),
          ]),
        ),
      );
}
