import 'package:go_router/go_router.dart';
import 'package:kings_of_asphalt/main.dart';
import 'package:kings_of_asphalt/ui/layout/main_scaffold.dart';
import 'package:kings_of_asphalt/ui/screens/home/home_screen.dart';
import 'package:kings_of_asphalt/ui/screens/map/map_screen.dart';
import 'package:kings_of_asphalt/ui/screens/perfil/perfil_screen.dart';
import 'package:kings_of_asphalt/ui/route/ruta_screen.dart';

var routes = GoRouter(
  initialLocation: '/app/route',
  // errorBuilder: (context, state) => const HomeScreen(),
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    ShellRoute(
        routes: [
          GoRoute(
              path: '/app/map',
              builder: (context, state) {
                return const MapsScreen();
              }),
          GoRoute(
              path: '/app/route',
              builder: (context, state) {
                return const RutaScreen();
              }),
          GoRoute(
              path: '/app/profile',
              builder: (context, state) {
                return const PerfilScreen();
              }),
        ],
        builder: (context, state, child) {
          return MainScaffold(
            child: child,
          );
        }),
  ],
);
