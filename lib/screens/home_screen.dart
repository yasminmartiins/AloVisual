import 'package:flutter/material.dart';

import '../models/accessibility_feature.dart';
import '../models/place.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../widgets/place_card.dart';

/// Tela inicial: lista de locais com selos, busca e filtros rápidos.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseService.instance;
  final _auth = AuthService.instance;

  final Set<AccessibilityFeature> _filters = {};
  bool _onlyMine = false;
  String _search = '';
  late Future<List<Place>> _placesFuture;

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  /// READ do CRUD: busca no banco aplicando os filtros escolhidos.
  void _loadPlaces() {
    setState(() {
      _placesFuture = _db.getPlaces(
        features: _filters,
        onlyUserId: _onlyMine ? _auth.currentUser?.id : null,
        search: _search,
      );
    });
  }

  void _toggleFilter(AccessibilityFeature feature) {
    _filters.contains(feature) ? _filters.remove(feature) : _filters.add(feature);
    _loadPlaces();
  }

  Future<void> _openNewPlace() async {
    final saved = await Navigator.of(context).pushNamed(AppRoutes.placeForm);
    if (saved == true) {
      _loadPlaces();
      _showMessage('Local cadastrado.');
    }
  }

  Future<void> _openDetails(Place place) async {
    final result = await Navigator.of(context)
        .pushNamed(AppRoutes.placeDetail, arguments: place.id);
    _loadPlaces(); // pode ter sido editado ou excluído
    if (result == 'excluido') _showMessage('Local excluído.');
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair da conta?'),
        content: const Text('Você vai precisar entrar de novo para cadastrar locais.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sair')),
        ],
      ),
    );
    if (confirmed != true) return;

    await _auth.logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.sign_language),
            SizedBox(width: 8),
            Text('AlôVisual', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: _confirmLogout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewPlace,
        icon: const Icon(Icons.add),
        label: const Text('Novo local'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Olá, ${user?.firstName ?? ''}!',
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('Locais com atendimento acessível para pessoas surdas.',
                        style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: (value) {
                        _search = value;
                        _loadPlaces();
                      },
                      decoration: const InputDecoration(
                        hintText: 'Buscar por nome ou endereço',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Filtros rápidos
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final feature in AccessibilityFeature.values) ...[
                      FilterChip(
                        avatar: Text(feature.emoji),
                        label: Text(feature.shortLabel),
                        selected: _filters.contains(feature),
                        selectedColor: feature.color.withValues(alpha: 0.18),
                        showCheckmark: false,
                        onSelected: (_) => _toggleFilter(feature),
                      ),
                      const SizedBox(width: 8),
                    ],
                    FilterChip(
                      avatar: const Icon(Icons.person_outline, size: 18),
                      label: const Text('Meus locais'),
                      selected: _onlyMine,
                      showCheckmark: false,
                      onSelected: (value) {
                        _onlyMine = value;
                        _loadPlaces();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: FutureBuilder<List<Place>>(
                  future: _placesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return _Message(
                        icon: Icons.error_outline,
                        text: 'Não foi possível carregar os locais.',
                        action: TextButton(
                            onPressed: _loadPlaces,
                            child: const Text('Tentar de novo')),
                      );
                    }
                    final places = snapshot.data!;
                    if (places.isEmpty) {
                      final filtering =
                          _filters.isNotEmpty || _onlyMine || _search.isNotEmpty;
                      return _Message(
                        icon: Icons.location_off_outlined,
                        text: filtering
                            ? 'Nenhum local com esses filtros.'
                            : 'Nenhum local cadastrado ainda.\n'
                                'Toque em "Novo local" para indicar o primeiro.',
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () async => _loadPlaces(),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: places.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final place = places[index];
                          return PlaceCard(
                            place: place,
                            isMine: place.isOwnedBy(user?.id),
                            onTap: () => _openDetails(place),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge),
            ?action, // só aparece se não for null
          ],
        ),
      ),
    );
  }
}
