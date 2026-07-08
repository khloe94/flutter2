import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EmployeShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const EmployeShell({super.key, required this.navigationShell});

  static const _tabs = [
    (Icons.access_time_outlined, Icons.access_time_rounded, 'Pointage'),
    (Icons.bar_chart_outlined, Icons.bar_chart_rounded, 'Statistiques'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
            color: Colors.white,
            border:
                Border(top: BorderSide(color: Color(0xFFEEEEEE), width: .5))),
        child: SafeArea(
            top: false,
            child: SizedBox(
              height: 58,
              child: Row(
                  children: List.generate(_tabs.length, (i) {
                final sel = navigationShell.currentIndex == i;
                return Expanded(
                    child: GestureDetector(
                  onTap: () => navigationShell.goBranch(i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(sel ? _tabs[i].$2 : _tabs[i].$1,
                            size: 22,
                            color: sel
                                ? const Color(0xFF1D9E75)
                                : const Color(0xFF999999)),
                        const SizedBox(height: 2),
                        Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                                color: sel
                                    ? const Color(0xFF1D9E75)
                                    : Colors.transparent,
                                shape: BoxShape.circle)),
                        const SizedBox(height: 1),
                        Text(_tabs[i].$3,
                            style: TextStyle(
                                fontSize: 9,
                                color: sel
                                    ? const Color(0xFF1D9E75)
                                    : const Color(0xFF999999),
                                fontWeight:
                                    sel ? FontWeight.w600 : FontWeight.normal)),
                      ]),
                ));
              })),
            )),
      ),
    );
  }
}
