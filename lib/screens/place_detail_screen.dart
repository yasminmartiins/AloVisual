import 'package:flutter/material.dart';

import '../models/accessibility_feature.dart';
import '../models/place.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../utils/formatters.dart';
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
        icon: const Icon(Icons.delete_outline),
        title: const Text('Excluir local?'),
        content: Text('"${place.name}" será apagado e não dá para desfazer.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final deleted = await _db.deletePlace(
        placeId: place.id!, userId: AuthService.instance.currentUser!.id!);
    if (!mounted) return;
    if (deleted == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Você só pode excluir locais que cadastrou.')));
      return;
    }
    Navigator.of(context).pop('excluido');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Place?>(
      future: _placeFuture,
      builder: (context, snapshot) {
        final place = snapshot.data;
        final loading = snapshot.connectionState != ConnectionState.done;
        final isMine =
            place?.isOwnedBy(AuthService.instance.currentUser?.id) ?? false;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detalhes do local'),
            actions: [
              if (isMine) ...[
                IconButton(
                  tooltip: 'Editar',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _edit(place!),
                ),
                IconButton(
                  tooltip: 'Excluir',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(place!),
                ),
              ],
            ],
          ),
          body: loading
              ? const Center(child: CircularProgressIndicator())
              : place == null
                  ? const Center(child: Text('Este local não existe mais.'))
                  : _Details(place: place, isMine: isMine),
        );
      },
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.place, required this.isMine});

  final Place place;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Icon(place.category.icon, color: scheme.primary),
                const SizedBox(width: 8),
                Text(place.category.label,
                    style: theme.textTheme.labelLarge
                        ?.copyWith(color: scheme.primary)),
              ],
            ),
            const SizedBox(height: 8),
            Text(place.name,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined, size: 20),
                const SizedBox(width: 6),
                Expanded(
                    child: Text(place.address, style: theme.textTheme.bodyLarge)),
              ],
            ),
            const SizedBox(height: 24),
            Text('Recursos de acessibilidade',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            // Mostra os três recursos, com "sim" ou "não", para ficar claro
            // também o que o local NÃO oferece.
            for (final feature in AccessibilityFeature.values)
              _FeatureRow(feature: feature, available: place.has(feature)),
            const SizedBox(height: 24),
            Text('Como funciona o atendimento',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            LibrasDescription(text: place.description),
            const SizedBox(height: 24),
            Text(
              isMine
                  ? 'Cadastrado por você em ${formatDate(place.createdAt)}'
                  : 'Cadastrado por ${place.ownerName ?? 'outro usuário'} '
                      'em ${formatDate(place.createdAt)}',
              style: theme.textTheme.bodySmall,
            ),
            if (place.updatedAt.isAfter(place.createdAt))
              Text('Atualizado em ${formatDate(place.updatedAt)}',
                  style: theme.textTheme.bodySmall),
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
    final color = available ? feature.color : Colors.grey.shade600;
    return Semantics(
      label: '${feature.label}: ${available ? 'tem' : 'não tem'}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Opacity(
              opacity: available ? 1 : 0.4,
              child: Text(feature.emoji, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                feature.label,
                style: TextStyle(
                  fontSize: 16,
                  color: color,
                  fontWeight: available ? FontWeight.w700 : FontWeight.w400,
                  decoration: available ? null : TextDecoration.lineThrough,
                ),
              ),
            ),
            Icon(available ? Icons.check_circle : Icons.cancel_outlined,
                color: color),
          ],
        ),
      ),
    );
  }
}
