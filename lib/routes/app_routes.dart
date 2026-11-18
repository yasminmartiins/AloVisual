import 'package:flutter/material.dart';

import '../models/place.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/place_detail_screen.dart';
import '../screens/place_form_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/register_screen.dart';
import '../services/auth_service.dart';

/// Rotas (telas) do app e a proteção das telas internas.
///
/// Toda navegação passa por [onGenerateRoute]. Se a rota é protegida e
/// ninguém está logado, a pessoa é mandada para o login. Isso vale até
/// para quem digita o endereço direto no navegador (ex.: .../#/home).
class AppRoutes {
  AppRoutes._();

  static const login = '/login';
  static const register = '/cadastro';
  static const home = '/home';
  static const placeForm = '/local/formulario';
  static const placeDetail = '/local/detalhes';
  static const profile = '/perfil';

  /// Telas que só podem ser abertas por usuários autenticados.
  static const _protected = {home, placeForm, placeDetail, profile};

  /// Telas que não fazem sentido para quem já está logado.
  static const _guestOnly = {login, register};

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final loggedIn = AuthService.instance.isLoggedIn;
    var name = settings.name ?? '/';

    // Rota "/" (ou desconhecida): decide pelo login.
    if (name == '/' || !_known.contains(name)) {
      name = loggedIn ? home : login;
    }
    if (_protected.contains(name) && !loggedIn) name = login;
    if (_guestOnly.contains(name) && loggedIn) name = home;

    final args = settings.arguments;

    final Widget page = switch (name) {
      login => const LoginScreen(),
      register => const RegisterScreen(),
      profile => const ProfileScreen(),
      placeForm => PlaceFormScreen(place: args is Place ? args : null),
      placeDetail when args is int => PlaceDetailScreen(placeId: args),
      // Detalhes sem id (ex.: endereço digitado à mão) volta para a home.
      _ => const HomeScreen(),
    };

    final finalName = page is HomeScreen ? home : name;
    return MaterialPageRoute(
      builder: (_) => page,
      settings: RouteSettings(name: finalName, arguments: args),
    );
  }

  static const _known = {
    login,
    register,
    home,
    placeForm,
    placeDetail,
    profile,
  };
}
