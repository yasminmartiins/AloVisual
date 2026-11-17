import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/accessibility_feature.dart';
import '../models/place.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/responsive.dart';
import '../widgets/libras_description.dart';

/// Detalhes de um local, com o botão "Ver em Libras".
/// Quem cadastrou o local vê também os botões Editar e Excluir.
class PlaceDetailScreen extends StatefulWidget {
  const PlaceDetailScreen({super.key, required this.placeId});

  final int placeId;

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  final _db = DatabaseService.instance;
  late Future<Place?> _placeFuture;

  @override
  void initState() {
    super.initState();
    _placeFuture = _db.getPlaceById(widget.placeId);
  }

  void _reload() =>
      setState(() => _placeFuture = _db.getPlaceById(widget.placeId));

  Future<void> _edit(Place place) async {
    final saved = await Navigator.of(context)
        .pushNamed(AppRoutes.placeForm, arguments: place);
    if (saved == true) {
      _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Alterações salvas.')));
    }
  }

  /// DELETE do CRUD, sempre com confirmação.
  Future<void> _delete(Place place) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_outline, color: AppColors.danger),
        title: const Text('Excluir local?'),
        content: Text('"${place.name}" será apagado e não dá para desfazer.'),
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
    if (confirmed != true) return;

    final deleted = await _db.deletePlace(
      placeId: place.id!,
      userId: AuthService.instance.currentUser!.id!,
    );
    if (!mounted) return;
    if (deleted == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Você só pode excluir locais que cadastrou.'),
        ),
      );
      return;
    }
    Navigator.of(context).pop('excluido');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Place?>(
      future: _placeFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final place = snapshot.data;
        if (place == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Este local não existe mais.')),
          );
        }
        final isMine = place.isOwnedBy(AuthService.instance.currentUser?.id);

        return Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                _Header(
                  place: place,
                  isMine: isMine,
                  onEdit: () => _edit(place),
                  onDelete: () => _delete(place),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Padding(
                      padding: EdgeInsets.all(context.isCompact ? 16 : 32),
                      child: _Body(place: place, isMine: isMine),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Cabeçalho na cor da categoria: voltar, ações do dono, nome, endereço
/// e botão do site oficial.
class _Header extends StatelessWidget {
  const _Header({
    required this.place,
    required this.isMine,
    required this.onEdit,
    required this.onDelete,
  });

  final Place place;
  final bool isMine;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  Future<void> _openWebsite(BuildContext context) async {
    var url = place.website!.trim();
    if (!url.startsWith('http')) url = 'https://$url';
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o site.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = place.category.color;
    final compact = context.isCompact;
    final whiteButton = OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      side: const BorderSide(color: Colors.white54, width: 1.5),
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(color, Colors.black, 0.35)!, color],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 8 : 24,
                8,
                compact ? 16 : 32,
                32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Voltar',
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                      const Spacer(),
                      if (isMine && compact) ...[
                        IconButton(
                          tooltip: 'Editar',
                          onPressed: onEdit,
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Excluir',
                          onPressed: onDelete,
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.white,
                          ),
                        ),
                      ],
                      if (isMine && !compact) ...[
                        OutlinedButton.icon(
                          style: whiteButton,
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Editar'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          style: whiteButton,
                          onPressed: onDelete,
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Excluir'),
                        ),
                      ],
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: compact ? 8 : 16, top: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                place.category.icon,
                                size: 16,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                place.category.label.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          place.name,
                          style:
                              (compact
                                      ? theme.textTheme.headlineSmall
                                      : theme.textTheme.headlineLarge)
                                  ?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.place_outlined,
                                color: Colors.white70,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${place.address}\n${place.city}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 16,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (place.website != null &&
                            place.website!.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.ink,
                              minimumSize: const Size(0, 46),
                            ),
                            onPressed: () => _openWebsite(context),
                            icon: const Icon(Icons.open_in_new, size: 18),
                            label: const Text('Site oficial'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.place, required this.isMine});

  final Place place;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final service = _Section(
      title: 'Como funciona o atendimento',
      icon: Icons.record_voice_over_outlined,
      child: LibrasDescription(text: place.description),
    );
    final features = _Section(
      title: 'Recursos de acessibilidade',
      icon: Icons.accessibility_new,
      child: Column(
        children: [
          for (final feature in AccessibilityFeature.values)
            _FeatureRow(feature: feature, available: place.has(feature)),
        ],
      ),
    );
    final info = _Section(
      title: 'Sobre o cadastro',
      icon: Icons.info_outline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isMine
                ? 'Cadastrado por você em ${formatDate(place.createdAt)}.'
                : 'Cadastrado por ${place.ownerName ?? 'outro usuário'} '
                      'em ${formatDate(place.createdAt)}.',
          ),
          if (place.updatedAt.isAfter(place.createdAt))
            Text('Atualizado em ${formatDate(place.updatedAt)}.'),
          const SizedBox(height: 8),
          const Text(
            'As informações podem mudar. Na dúvida, confirme no site oficial antes de ir.',
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
        ],
      ),
    );

    if (context.screenSize == ScreenSize.compact) {
      return Column(
        children: [
          service,
          const SizedBox(height: 16),
          features,
          const SizedBox(height: 16),
          info,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 7, child: service),
        const SizedBox(width: 24),
        Expanded(
          flex: 5,
          child: Column(children: [features, const SizedBox(height: 24), info]),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.indigo),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.feature, required this.available});

  final AccessibilityFeature feature;
  final bool available;

  @override
  Widget build(BuildContext context) {
    final color = available ? feature.color : AppColors.muted;
    return Semantics(
      label: '${feature.label}: ${available ? 'tem' : 'não informado'}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: available
                    ? feature.color.withValues(alpha: 0.12)
                    : AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(feature.icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    feature.label,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: available ? AppColors.ink : AppColors.muted,
                    ),
                  ),
                  Text(
                    feature.hint,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: available ? feature.color : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: available ? null : Border.all(color: AppColors.outline),
              ),
              child: Text(
                available ? 'Tem' : 'Não informado',
                style: TextStyle(
                  color: available ? Colors.white : AppColors.muted,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
