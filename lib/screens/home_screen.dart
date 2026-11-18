import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/accessibility_feature.dart';
import '../models/place.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/place_widgets.dart';

/// Tela inicial: números, busca, filtros e a grade de locais (READ do CRUD).
/// A grade se ajusta sozinha: 1 coluna no celular, 2 ou 3 no notebook.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseService.instance;
  final _user = AuthService.instance.currentUser!;

  // Filtros escolhidos
  final _busca = TextEditingController();
  final Set<AccessibilityFeature> _recursos = {};
  String? _cidade;
  bool _soMeus = false;

  // Dados vindos do banco
  List<Place> _locais = [];
  List<String> _cidades = [];
  Map<String, int> _numeros = {};

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  /// Busca no banco com os filtros atuais e redesenha a tela.
  Future<void> _carregar() async {
    final locais = await _db.getPlaces(
      features: _recursos,
      city: _cidade,
      userId: _soMeus ? _user.id : null,
      search: _busca.text,
    );
    final cidades = await _db.getCities();
    final numeros = await _db.getStats();
    setState(() {
      _locais = locais;
      _cidades = cidades;
      _numeros = numeros;
    });
  }

  /// Abre outra tela e, na volta, recarrega (algo pode ter mudado).
  Future<void> _abrir(String rota, [Object? argumento]) async {
    await Navigator.pushNamed(context, rota, arguments: argumento);
    if (mounted && AuthService.instance.isLoggedIn) _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrir(Routes.formulario),
        icon: const Icon(Icons.add),
        label: const Text('Novo local'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _cabecalho(),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _filtros(),
                      const SizedBox(height: 16),
                      Text(
                        '${_locais.length} locais encontrados',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _locais.isEmpty ? _listaVazia() : _grade(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Degradê com logo, botão do perfil, saudação, números e busca.
  Widget _cabecalho() {
    return GradientHeader(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AppLogo(size: 34, light: true),
                    const Spacer(),
                    // Círculo com as iniciais: abre o perfil.
                    IconButton(
                      tooltip: 'Meu perfil',
                      onPressed: () => _abrir(Routes.perfil),
                      icon: CircleAvatar(
                        backgroundColor: AppColors.amber,
                        child: Text(
                          AuthService.instance.currentUser?.initials ?? '',
                          style: const TextStyle(
                            color: AppColors.indigoDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Olá, ${AuthService.instance.currentUser?.firstName}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${_numeros['total'] ?? 0} locais acessíveis em ${_numeros['cidades'] ?? 0} cidades',
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _busca,
                  onChanged: (_) => _carregar(), // busca a cada letra digitada
                  decoration: const InputDecoration(
                    hintText: 'Buscar nome, endereço ou cidade',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Chips de filtro: recursos (com a quantidade), cidade e "Meus locais".
  Widget _filtros() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final recurso in AccessibilityFeature.values)
          FilterChip(
            avatar: Icon(recurso.icon, color: recurso.color),
            label: Text(
              '${recurso.shortLabel} (${_numeros[recurso.column] ?? 0})',
            ),
            selected: _recursos.contains(recurso),
            onSelected: (marcado) {
              marcado ? _recursos.add(recurso) : _recursos.remove(recurso);
              _carregar();
            },
          ),
        // Cidade: lista com as cidades que têm locais.
        DropdownButton<String?>(
          value: _cidade,
          hint: const Text('Todas as cidades'),
          underline: const SizedBox(),
          items: [
            const DropdownMenuItem(
              value: null,
              child: Text('Todas as cidades'),
            ),
            for (final cidade in _cidades)
              DropdownMenuItem(value: cidade, child: Text(cidade)),
          ],
          onChanged: (cidade) {
            _cidade = cidade;
            _carregar();
          },
        ),
        FilterChip(
          avatar: const Icon(Icons.bookmark_outline),
          label: const Text('Meus locais'),
          selected: _soMeus,
          onSelected: (marcado) {
            _soMeus = marcado;
            _carregar();
          },
        ),
      ],
    );
  }

  /// Grade de cards. maxCrossAxisExtent = largura máxima de cada card.
  Widget _grade() {
    return GridView.builder(
      shrinkWrap: true, // a grade fica dentro da página que já rola
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 400,
        mainAxisExtent: 320, // altura de cada card
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _locais.length,
      itemBuilder: (context, i) => PlaceCard(
        place: _locais[i],
        isMine: _locais[i].userId == _user.id,
        onTap: () => _abrir(Routes.detalhes, _locais[i].id),
      ),
    );
  }

  Widget _listaVazia() {
    return Center(
      child: Column(
        children: [
          SvgPicture.asset('assets/svg/empty.svg', width: 160),
          const Text(
            'Nenhum local encontrado.',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
