import 'package:flutter/material.dart';

import '../routes.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/app_logo.dart';
import '../widgets/form_widgets.dart';

/// Perfil: editar nome e e-mail, trocar a senha, sair e excluir a conta.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = AuthService.instance;

  // Formulário dos dados
  final _dadosKey = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: _auth.currentUser!.name);
  late final _email = TextEditingController(text: _auth.currentUser!.email);

  // Formulário da senha
  final _senhaKey = GlobalKey<FormState>();
  final _senhaAtual = TextEditingController();
  final _senhaNova = TextEditingController();

  int _quantidadeDeLocais = 0;

  @override
  void initState() {
    super.initState();
    DatabaseService.instance
        .countPlacesOf(_auth.currentUser!.id!)
        .then((total) => setState(() => _quantidadeDeLocais = total));
  }

  void _aviso(String texto) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texto)));

  /// Roda uma ação do AuthService e mostra o resultado (ou o erro).
  Future<void> _executar(Future<void> Function() acao, String sucesso) async {
    try {
      await acao();
      setState(() {}); // atualiza nome/e-mail no cabeçalho
      _aviso(sucesso);
    } on AuthException catch (e) {
      _aviso(e.message);
    }
  }

  void _salvarDados() {
    if (!_dadosKey.currentState!.validate()) return;
    _executar(
      () => _auth.updateProfile(_nome.text, _email.text),
      'Dados atualizados.',
    );
  }

  void _trocarSenha() {
    if (!_senhaKey.currentState!.validate()) return;
    _executar(() async {
      await _auth.changePassword(_senhaAtual.text, _senhaNova.text);
      _senhaAtual.clear();
      _senhaNova.clear();
    }, 'Senha alterada.');
  }

  Future<void> _sair() async {
    await _auth.logout();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
    }
  }

  /// Pede a senha num diálogo e exclui a conta.
  Future<void> _excluirConta() async {
    final senha = TextEditingController();
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir sua conta?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'A conta e os locais que você cadastrou serão apagados.',
            ),
            const SizedBox(height: 16),
            PasswordField(controller: senha, label: 'Sua senha'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;

    try {
      await _auth.deleteAccount(senha.text);
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
      }
    } on AuthException catch (e) {
      _aviso(e.message); // senha errada
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser!;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Cabeçalho: voltar, iniciais, nome, e-mail e quantos locais cadastrou.
            GradientHeader(
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                  ),
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: AppColors.amber,
                    child: Text(
                      user.initials,
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: AppColors.indigoDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    user.email,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$_quantidadeDeLocais locais cadastrados',
                    style: const TextStyle(
                      color: AppColors.amber,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Form(
                      key: _dadosKey,
                      child: SectionCard(
                        title: 'Dados pessoais',
                        icon: Icons.badge_outlined,
                        children: [
                          TextFormField(
                            controller: _nome,
                            validator: (v) =>
                                Validators.required(v, 'o seu nome', min: 3),
                            decoration: const InputDecoration(
                              labelText: 'Nome',
                              hintText: 'Como quer ser chamado(a)',
                            ),
                          ),
                          TextFormField(
                            controller: _email,
                            validator: Validators.email,
                            decoration: const InputDecoration(
                              labelText: 'E-mail',
                              hintText: 'nome@exemplo.com',
                            ),
                          ),
                          FilledButton(
                            onPressed: _salvarDados,
                            child: const Text('Salvar dados'),
                          ),
                        ],
                      ),
                    ),
                    Form(
                      key: _senhaKey,
                      child: SectionCard(
                        title: 'Trocar senha',
                        icon: Icons.lock_outline,
                        children: [
                          PasswordField(
                            controller: _senhaAtual,
                            label: 'Senha atual',
                            validator: Validators.password,
                          ),
                          PasswordField(
                            controller: _senhaNova,
                            label: 'Nova senha',
                            validator: Validators.password,
                          ),
                          FilledButton(
                            onPressed: _trocarSenha,
                            child: const Text('Trocar senha'),
                          ),
                        ],
                      ),
                    ),
                    SectionCard(
                      title: 'Conta',
                      icon: Icons.manage_accounts_outlined,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _sair,
                          icon: const Icon(Icons.logout),
                          label: const Text('Sair da conta'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _excluirConta,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.danger,
                          ),
                          icon: const Icon(Icons.delete_forever_outlined),
                          label: const Text('Excluir conta'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
