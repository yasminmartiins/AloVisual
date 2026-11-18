import 'package:flutter/material.dart';

import '../routes.dart';
import '../services/auth_service.dart';
import '../utils/validators.dart';
import '../widgets/auth_layout.dart';
import '../widgets/form_widgets.dart';

/// Tela de login: e-mail + senha.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  String? _erro; // mensagem da caixa vermelha (null = sem erro)

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) return; // campos vazios/errados
    try {
      await AuthService.instance.login(_email.text, _senha.text);
      if (!mounted) return;
      // Vai para a tela inicial e tira o login da pilha ("voltar" não volta).
      Navigator.pushNamedAndRemoveUntil(context, Routes.home, (_) => false);
    } on AuthException catch (e) {
      setState(() => _erro = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Que bom te ver de novo',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            if (_erro != null) ErrorBanner(_erro!),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: Validators.email,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                hintText: 'nome@exemplo.com',
                prefixIcon: Icon(Icons.alternate_email),
              ),
            ),
            PasswordField(
              controller: _senha,
              label: 'Senha',
              validator: Validators.password,
              onSubmitted: (_) => _entrar(), // Enter na senha já entra
            ),
            FilledButton(onPressed: _entrar, child: const Text('Entrar')),
            TextButton(
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, Routes.cadastro),
              child: const Text('Ainda não tem conta? Criar conta'),
            ),
          ],
        ),
      ),
    );
  }
}
