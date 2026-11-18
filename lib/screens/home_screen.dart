import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/accessibility_feature.dart';
import '../models/place.dart';
import '../models/place_stats.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/app_logo.dart';
import '../widgets/waves.dart';
import '../widgets/place_card.dart';

/// Tela inicial: painel com números, busca, filtros e a lista de locais.
///
/// - Notebook: barra lateral com busca e filtros + grade de cards.
/// - Celular: cabeçalho, chips de filtro rolando na horizontal e lista.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseService.instance;
  final _auth = AuthService.instance;
  final _searchController = TextEditingController();

  final Set<AccessibilityFeature> _filters = {};
  String? _city;
  bool _onlyMine = false;

  late Future<List<Place>> _placesFuture;
  PlaceStats _stats = PlaceStats.empty;
  List<String> _cities = [];

  bool get _hasFilters =>
      _filters.isNotEmpty ||
      _city != null ||
      _onlyMine ||
      _searchController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadPlaces();
    _loadSummary();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// READ do CRUD: busca no banco aplicando os filtros escolhidos.
  void _loadPlaces() {
    setState(() {
      _placesFuture = _db.getPlaces(
        features: _filters,
        city: _city,
        onlyUserId: _onlyMine ? _auth.currentUser?.id : null,
        search: _searchController.text,
      );
    });
  }

  /// Números do painel e lista de cidades (mudam quando há cadastro/exclusão).
  Future<void> _loadSummary() async {
    final stats = await _db.getStats();
    final cities = await _db.getCities();
    if (!mounted) return;
    setState(() {
      _stats = stats;
      _cities = cities;
      if (_city != null && !cities.contains(_city)) _city = null;
    });
  }

  void _refreshAll() {
    _loadPlaces();
    _loadSummary();
  }

  void _toggleFilter(AccessibilityFeature feature) {
    _filters.contains(feature)
        ? _filters.remove(feature)
        : _filters.add(feature);
    _loadPlaces();
  }

  void _setCity(String? city) {
    _city = city;
    _loadPlaces();
  }

  void _setOnlyMine(bool value) {
    _onlyMine = value;
    _loadPlaces();
  }

  void _clearFilters() {
    _filters.clear();
    _city = null;
    _onlyMine = false;
    _searchController.clear();
    _loadPlaces();
  }

  Future<void> _openNewPlace() async {
    final saved = await Navigator.of(context).pushNamed(AppRoutes.placeForm);
    if (saved == true) {
      _refreshAll();
      _showMessage('Local cadastrado. Obrigado por contribuir!');
    }
  }

  Future<void> _openDetails(Place place) async {
    final result = await Navigator.of(context)
        .pushNamed(AppRoutes.placeDetail, arguments: place.id);
    _refreshAll(); // pode ter sido editado ou excluído
    if (result == 'excluido') _showMessage('Local excluído.');
  }

  /// Abre o perfil; na volta, atualiza nome e lista (a conta pode ter mudado).
  Future<void> _openProfile() async {
    await Navigator.of(context).pushNamed(AppRoutes.profile);
    if (!mounted || !_auth.isLoggedIn) return;
    setState(() {});
    _refreshAll();
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.logout),
        title: const Text('Sair da conta?'),
        content: const Text(
          'Você vai precisar entrar de novo para cadastrar locais.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await _auth.logout();
    if (!mounted) return;
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // ---------------------------------------------------------------------
  // Layout
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return context.isExpanded ? _buildWide(context) : _buildNarrow(context);
  }

  /// Notebook: barra lateral + conteúdo.
  Widget _buildWide(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          SizedBox(
            width: 300,
            child: _Sidebar(
              searchController: _searchController,
              onSearch: (_) => _loadPlaces(),
              filters: _filters,
              onToggleFilter: _toggleFilter,
              stats: _stats,
              cities: _cities,
              city: _city,
              onCity: _setCity,
              onlyMine: _onlyMine,
              onOnlyMine: _setOnlyMine,
              onLogout: _confirmLogout,
              onProfile: _openProfile,
            ),
          ),
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(40, 36, 40, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: _Greeting(
                                name: _auth.currentUser?.firstName,
                              ),
                            ),
                            FilledButton.icon(
                              onPressed: _openNewPlace,
                              icon: const Icon(Icons.add),
                              label: const Text('Novo local'),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        _StatsBanner(stats: _stats),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
                ..._results(
                  padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
                  grid: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Celular e tablet: cabeçalho + chips + lista (ou grade de 2 colunas).
  Widget _buildNarrow(BuildContext context) {
    final medium = context.screenSize == ScreenSize.medium;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewPlace,
        icon: const Icon(Icons.add),
        label: const Text('Novo local'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refreshAll(),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _NarrowHeader(
                name: _auth.currentUser?.firstName,
                stats: _stats,
                searchController: _searchController,
                onSearch: (_) => _loadPlaces(),
                onProfile: _openProfile,
              ),
            ),
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    for (final feature in AccessibilityFeature.values) ...[
                      _FeatureChip(
                        feature: feature,
                        selected: _filters.contains(feature),
                        onTap: () => _toggleFilter(feature),
                      ),
                      const SizedBox(width: 8),
                    ],
                    _CityChip(cities: _cities, city: _city, onCity: _setCity),
                    const SizedBox(width: 8),
                    FilterChip(
                      avatar: const Icon(Icons.bookmark_outline, size: 18),
                      label: const Text('Meus locais'),
                      selected: _onlyMine,
                      showCheckmark: false,
                      onSelected: _setOnlyMine,
                    ),
                  ],
                ),
              ),
            ),
            ..._results(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              grid: medium,
            ),
          ],
        ),
      ),
    );
  }

  /// Título "N locais" + a lista/grade (ou carregando / vazio / erro).
  List<Widget> _results({required EdgeInsets padding, required bool grid}) {
    return [
      FutureBuilder<List<Place>>(
        future: _placesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              ),
            );
          }
          if (snapshot.hasError) {
            return SliverToBoxAdapter(
              child: _EmptyState(
                title: 'Não foi possível carregar os locais.',
                actionLabel: 'Tentar de novo',
                onAction: _loadPlaces,
              ),
            );
          }

          final places = snapshot.data!;
          if (places.isEmpty) {
            return SliverToBoxAdapter(
              child: _hasFilters
                  ? _EmptyState(
                      title: 'Nenhum local com esses filtros.',
                      actionLabel: 'Limpar filtros',
                      onAction: _clearFilters,
                    )
                  : _EmptyState(
                      title: 'Nenhum local cadastrado ainda.',
                      actionLabel: 'Cadastrar o primeiro',
                      onAction: _openNewPlace,
                    ),
            );
          }

          final userId = _auth.currentUser?.id;
          Widget card(Place place, {required bool expand}) => PlaceCard(
            place: place,
            isMine: place.isOwnedBy(userId),
            expand: expand,
            onTap: () => _openDetails(place),
          );

          return SliverMainAxisGroup(
            slivers: [
              SliverPadding(
                padding: padding.copyWith(top: 0, bottom: 12),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Text(
                        places.length == 1
                            ? '1 local encontrado'
                            : '${places.length} locais encontrados',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      if (_hasFilters)
                        TextButton.icon(
                          onPressed: _clearFilters,
                          icon: const Icon(
                            Icons.filter_alt_off_outlined,
                            size: 18,
                          ),
                          label: const Text('Limpar filtros'),
                        ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: padding,
                sliver: grid
                    ? SliverGrid.builder(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 400,
                              mainAxisExtent: 318,
                              crossAxisSpacing: 18,
                              mainAxisSpacing: 18,
                            ),
                        itemCount: places.length,
                        itemBuilder: (_, i) => card(places[i], expand: true),
                      )
                    : SliverList.separated(
                        itemCount: places.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => card(places[i], expand: false),
                      ),
              ),
            ],
          );
        },
      ),
    ];
  }
}

// -----------------------------------------------------------------------
// Peças da tela
// -----------------------------------------------------------------------

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Olá, ${name ?? ''}', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          'Onde você quer ser atendido(a) hoje?',
          style: theme.textTheme.titleMedium?.copyWith(
            color: AppColors.muted,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

/// Faixa em degradê com o total de locais, de cidades e por recurso.
class _StatsBanner extends StatelessWidget {
  const _StatsBanner({required this.stats});

  final PlaceStats stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned(right: 0, top: 0, child: const Waves(width: 300)),
          Padding(
            padding: const EdgeInsets.all(28),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${stats.total} locais acessíveis',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stats.cities == 1
                            ? 'em 1 cidade'
                            : 'em ${stats.cities} cidades',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                for (final feature in AccessibilityFeature.values)
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: _StatPill(
                      feature: feature,
                      count: stats.count(feature),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.feature, required this.count});

  final AccessibilityFeature feature;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.indigoDark.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(feature.icon, color: AppColors.amber),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            feature.shortLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

/// Barra lateral do notebook.
class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.searchController,
    required this.onSearch,
    required this.filters,
    required this.onToggleFilter,
    required this.stats,
    required this.cities,
    required this.city,
    required this.onCity,
    required this.onlyMine,
    required this.onOnlyMine,
    required this.onLogout,
    required this.onProfile,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final Set<AccessibilityFeature> filters;
  final ValueChanged<AccessibilityFeature> onToggleFilter;
  final PlaceStats stats;
  final List<String> cities;
  final String? city;
  final ValueChanged<String?> onCity;
  final bool onlyMine;
  final ValueChanged<bool> onOnlyMine;
  final VoidCallback onLogout;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sectionStyle = theme.textTheme.labelMedium?.copyWith(
      color: AppColors.muted,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
    );

    // Material (e não Container com cor) para os efeitos de toque
    // do SwitchListTile aparecerem.
    return Material(
      color: Colors.white,
      shape: const Border(right: BorderSide(color: AppColors.outline)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AppLogo(size: 36),
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: searchController,
                  onChanged: onSearch,
                  decoration: const InputDecoration(
                    hintText: 'Buscar nome, endereço, cidade',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 28),
                Text('RECURSOS', style: sectionStyle),
                const SizedBox(height: 10),
                for (final feature in AccessibilityFeature.values)
                  _FeatureFilterTile(
                    feature: feature,
                    count: stats.count(feature),
                    selected: filters.contains(feature),
                    onTap: () => onToggleFilter(feature),
                  ),
                const SizedBox(height: 24),
                Text('CIDADE', style: sectionStyle),
                const SizedBox(height: 10),
                DropdownButtonFormField<String?>(
                  key: ValueKey(city), // recria quando os filtros são limpos
                  initialValue: city,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Todas as cidades'),
                    ),
                    for (final c in cities)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: onCity,
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  value: onlyMine,
                  onChanged: onOnlyMine,
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Só os que eu cadastrei',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          _UserCard(onLogout: onLogout, onProfile: onProfile),
        ],
      ),
    );
  }
}

class _FeatureFilterTile extends StatelessWidget {
  const _FeatureFilterTile({
    required this.feature,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final AccessibilityFeature feature;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: selected
                  ? feature.color.withValues(alpha: 0.10)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? feature.color : AppColors.outline,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: selected
                        ? feature.color
                        : feature.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    feature.icon,
                    size: 20,
                    color: selected ? Colors.white : feature.color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    feature.shortLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                Text(
                  '$count',
                  style: TextStyle(
                    color: selected ? feature.color : AppColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.onLogout, required this.onProfile});

  final VoidCallback onLogout;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final initials = (user?.name ?? '?')
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((p) => p.isEmpty ? '' : p[0].toUpperCase())
        .join();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.indigo,
            foregroundColor: Colors.white,
            child: Text(
              initials,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: onProfile,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    user?.email ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                    ),
                  ),
                  const Text(
                    'Ver perfil',
                    style: TextStyle(
                      color: AppColors.indigo,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Sair',
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
    );
  }
}

/// Cabeçalho do celular: degradê com logo, saudação, números e busca.
class _NarrowHeader extends StatelessWidget {
  const _NarrowHeader({
    required this.name,
    required this.stats,
    required this.searchController,
    required this.onSearch,
    required this.onProfile,
  });

  final String? name;
  final PlaceStats stats;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: 230,
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(
            gradient: AppColors.brandGradient,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          ),
          child: Align(
            alignment: Alignment.topRight,
            child: const Waves(width: 240),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 8, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AppLogo(size: 34, light: true),
                    const Spacer(),
                    Semantics(
                      button: true,
                      label: 'Meu perfil',
                      child: InkWell(
                        onTap: onProfile,
                        customBorder: const CircleBorder(),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: CircleAvatar(
                            radius: 19,
                            backgroundColor: AppColors.amber,
                            foregroundColor: AppColors.indigoDark,
                            child: Text(
                              _initials(name ?? ''),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'Olá, ${name ?? ''}',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${stats.total} locais acessíveis em ${stats.cities} '
                  '${stats.cities == 1 ? 'cidade' : 'cidades'}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Material(
                    elevation: 6,
                    shadowColor: AppColors.indigoDark.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(14),
                    child: TextField(
                      controller: searchController,
                      onChanged: onSearch,
                      decoration: const InputDecoration(
                        hintText: 'Buscar nome, endereço, cidade',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({
    required this.feature,
    required this.selected,
    required this.onTap,
  });

  final AccessibilityFeature feature;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      avatar: Icon(
        feature.icon,
        size: 18,
        color: selected ? Colors.white : feature.color,
      ),
      label: Text(feature.shortLabel),
      selected: selected,
      showCheckmark: false,
      selectedColor: feature.color,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.ink,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide(color: selected ? feature.color : AppColors.outline),
      onSelected: (_) => onTap(),
    );
  }
}

class _CityChip extends StatelessWidget {
  const _CityChip({
    required this.cities,
    required this.city,
    required this.onCity,
  });

  final List<String> cities;
  final String? city;
  final ValueChanged<String?> onCity;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String?>(
      tooltip: 'Escolher cidade',
      onSelected: (value) => onCity(value == '' ? null : value),
      itemBuilder: (_) => [
        const PopupMenuItem(value: '', child: Text('Todas as cidades')),
        for (final c in cities) PopupMenuItem(value: c, child: Text(c)),
      ],
      child: Chip(
        avatar: const Icon(Icons.location_city_outlined, size: 18),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(city ?? 'Cidade'),
            const Icon(Icons.arrow_drop_down, size: 20),
          ],
        ),
        backgroundColor: city != null
            ? AppColors.amber.withValues(alpha: 0.4)
            : null,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
      child: Column(
        children: [
          SvgPicture.asset(
            'assets/svg/empty.svg',
            width: 180,
            excludeFromSemantics: true,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

/// Iniciais do nome (até duas letras), para o avatar.
String _initials(String name) => name
    .trim()
    .split(RegExp(r's+'))
    .where((p) => p.isNotEmpty)
    .take(2)
    .map((p) => p[0].toUpperCase())
    .join();
