import 'package:flutter/material.dart';

import 'models/place.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/place_detail_screen.dart';
import 'screens/place_form_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'services/auth_service.dart';

/// Rotas (telas) do app e a proteção das telas internas.
///
/// Para abrir uma tela: Navigator.pushNamed(context, Routes.perfil).
/// Para criar uma tela nova: crie a constante, acrescente no `switch` e,
/// se ela exigir login, deixe-a fora de `publicas`.
class Routes {
  static const login = '/login';
  static const cadastro = '/cadastro';
  static const home = '/home';
  // Formulário: recebe um Place (editar) ou nada (local novo).
  static const formulario = '/local/formulario';
  // Detalhes: recebe o id do local.
  static const detalhes = '/local/detalhes';
  static const perfil = '/perfil';

  /// Telas que podem ser abertas sem login.
  static const publicas = {login, cadastro};

  static Route<dynamic> generate(RouteSettings settings) {
    final logado = AuthService.instance.isLoggedIn;
    var name = settings.name ?? home;
    final args = settings.arguments;

    // Proteção: sem login, qualquer tela interna vira a tela de login.
    // Isso vale até para quem digita o endereço no navegador (#/home).
    if (!logado && !publicas.contains(name)) name = login;
    // Quem já está logado não precisa ver login/cadastro.
    if (logado && publicas.contains(name)) name = home;

    final Widget tela = switch (name) {
      login => const LoginScreen(),
      cadastro => const RegisterScreen(),
      perfil => const ProfileScreen(),
      formulario => PlaceFormScreen(place: args as Place?),
      detalhes when args is int => PlaceDetailScreen(placeId: args),
      _ => const HomeScreen(), // "/" ou endereço desconhecido
    };

    return MaterialPageRoute(
      builder: (_) => tela,
      settings: RouteSettings(
        name: tela is HomeScreen ? home : name,
        arguments: args,
      ),
    );
  }
}
