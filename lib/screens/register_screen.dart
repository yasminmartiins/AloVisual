import 'package:flutter/material.dart';

import '../routes.dart';
import '../services/auth_service.dart';
import '../utils/validators.dart';
import '../widgets/auth_layout.dart';
import '../widgets/form_widgets.dart';

/// Tela de cadastro: nome, e-mail, senha e confirmação.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmar = TextEditingController();
  String? _erro;

  Future<void> _criarConta() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await AuthService.instance.register(_nome.text, _email.text, _senha.text);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, Routes.home, (_) => false);
    } on AuthException catch (e) {
      setState(() => _erro = e.message); // ex.: e-mail já cadastrado
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Crie sua conta',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            if (_erro != null) ErrorBanner(_erro!),
            TextFormField(
              controller: _nome,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.required(v, 'o seu nome', min: 3),
              decoration: const InputDecoration(
                labelText: 'Nome',
                hintText: 'Como quer ser chamado(a)',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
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
            ),
            PasswordField(
              controller: _confirmar,
              label: 'Confirmar senha',
              validator: (v) => Validators.confirmPassword(v, _senha.text),
              onSubmitted: (_) => _criarConta(),
            ),
            FilledButton(
              onPressed: _criarConta,
              child: const Text('Criar conta'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, Routes.login),
              child: const Text('Já tem conta? Entrar'),
            ),
          ],
        ),
      ),
    );
  }
}
