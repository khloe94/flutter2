import 'package:go_router/go_router.dart';

import '../screens/onboarding/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/creer_entreprise_screen.dart';
import '../screens/admin/admin_shell.dart';
import '../screens/admin/home_tab.dart';
import '../screens/admin/pointages_tab.dart';
import '../screens/admin/employes_tab.dart';
import '../screens/admin/rapports_tab.dart';
import '../screens/admin/reglages_tab.dart';
import '../screens/employe/employe_shell.dart';
import '../screens/employe/pointage_tab.dart';
import '../screens/employe/historique_tab.dart';
import '../screens/employe/profil_tab.dart';

class AppRouter {
  static GoRouter router({
    required bool isFirstLaunch,
    String? authToken,
    String? userRole,
  }) {
    String initial;
    if (isFirstLaunch) {
      initial = '/onboarding';
    } else if (authToken != null && userRole != null) {
      initial = userRole == 'admin' ? '/admin/home' : '/employe/pointage';
    } else {
      initial = '/login';
    }

    return GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/creer-entreprise',
          builder: (context, state) => const CreerEntrepriseScreen(),
        ),

        // Shell Admin
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              AdminShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/home',
                  builder: (context, state) => const AdminHomeTab(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/pointages',
                  builder: (context, state) => const AdminPointagesTab(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/employes',
                  builder: (context, state) => const AdminEmployesTab(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/rapports',
                  builder: (context, state) => const AdminRapportsTab(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/reglages',
                  builder: (context, state) => const AdminReglagesTab(),
                ),
              ],
            ),
          ],
        ),

        // Shell Employé
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              EmployeShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/employe/pointage',
                  builder: (context, state) => const EmployePointageTab(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/employe/historique',
                  builder: (context, state) => const EmployeHistoriqueTab(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/employe/profil',
                  builder: (context, state) => const EmployeProfilTab(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
