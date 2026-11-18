import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/accessibility_feature.dart';
import '../models/place.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/links.dart';
import '../utils/responsive.dart';
import '../widgets/libras_description.dart';
import '../widgets/place_image.dart';

/// Detalhes de um local: foto, ações rápidas (WhatsApp, rota, site,
/// e-mail), "Ver em Libras", horário, contatos e recursos.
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

  Future<void> _copyInfo(Place place) async {
    final text = [
      place.name,
      '${place.address} - ${place.city}',
      if (place.openingHours != null) 'Horário: ${place.openingHours}',
      if (place.whatsapp != null)
        'WhatsApp: ${Links.formatPhone(place.whatsapp!)}',
      if (place.website != null) place.website!,
      'Recursos: ${place.features.map((f) => f.label).join(', ')}',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Informações copiadas. É só colar onde quiser.'),
      ),
    );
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
        final compact = context.isCompact;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              _HeroHeader(
                place: place,
                isMine: isMine,
                onEdit: () => _edit(place),
                onDelete: () => _delete(place),
                onCopy: () => _copyInfo(place),
              ),
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        compact ? 16 : 32,
                        20,
                        compact ? 16 : 32,
                        40,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _QuickActions(place: place),
                          const SizedBox(height: 20),
                          _Body(place: place, isMine: isMine),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Cabeçalho com a foto do local. Ao rolar, encolhe e vira uma barra.
class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.place,
    required this.isMine,
    required this.onEdit,
    required this.onDelete,
    required this.onCopy,
  });

  final Place place;
  final bool isMine;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final compact = context.isCompact;
    final theme = Theme.of(context);

    Widget roundButton(IconData icon, String tooltip, VoidCallback onTap) =>
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: IconButton.filled(
            tooltip: tooltip,
            onPressed: onTap,
            style: IconButton.styleFrom(
              backgroundColor: Colors.black.withValues(alpha: 0.35),
              foregroundColor: Colors.white,
            ),
            icon: Icon(icon),
          ),
        );

    return SliverAppBar(
      pinned: true,
      expandedHeight: compact ? 300 : 400,
      backgroundColor: Color.lerp(place.category.color, Colors.black, 0.3),
      foregroundColor: Colors.white,
      leading: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Center(
          child: IconButton.filled(
            tooltip: 'Voltar',
            onPressed: () => Navigator.of(context).maybePop(),
            style: IconButton.styleFrom(
              backgroundColor: Colors.black.withValues(alpha: 0.35),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.arrow_back),
          ),
        ),
      ),
      actions: [
        roundButton(Icons.content_copy, 'Copiar informações', onCopy),
        if (isMine) ...[
          roundButton(Icons.edit_outlined, 'Editar', onEdit),
          roundButton(Icons.delete_outline, 'Excluir', onDelete),
        ],
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Stack(
          fit: StackFit.expand,
          children: [
            PlaceImage(place: place, iconSize: 72),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x66000000),
                    Colors.transparent,
                    Color(0xCC000000),
                  ],
                  stops: [0, 0.35, 1],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              // Largura do conteúdo (1200) para alinhar com o corpo da página.
              child: SizedBox(
                width: 1200,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 20 : 40,
                    0,
                    compact ? 20 : 40,
                    24,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: place.category.color,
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
                      const SizedBox(height: 10),
                      Text(
                        place.name,
                        style:
                            (compact
                                    ? theme.textTheme.headlineSmall
                                    : theme.textTheme.headlineLarge)
                                ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            color: Colors.white70,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              place.city,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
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
}

/// Botões grandes para agir na hora: WhatsApp, rota, site e e-mail.
class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final actions = <Widget>[
      if (place.whatsapp != null)
        _ActionButton(
          icon: Icons.chat,
          label: 'WhatsApp',
          color: const Color(0xFF128C7E),
          primary: true,
          onTap: () => Links.open(
            context,
            Links.whatsapp(
              place.whatsapp!,
              message: Links.whatsappMessage(place),
            ),
          ),
        ),
      _ActionButton(
        icon: Icons.directions_outlined,
        label: 'Como chegar',
        color: AppColors.indigo,
        primary: place.whatsapp == null,
        onTap: () => Links.open(context, Links.map(place)),
      ),
      if (place.website != null)
        _ActionButton(
          icon: Icons.language,
          label: 'Site oficial',
          color: AppColors.indigo,
          onTap: () => Links.open(context, Links.website(place.website!)),
        ),
      if (place.email != null)
        _ActionButton(
          icon: Icons.mail_outline,
          label: 'E-mail',
          color: AppColors.indigo,
          onTap: () => Links.open(
            context,
            Links.email(place.email!, subject: 'Atendimento - AlôVisual'),
          ),
        ),
    ];

    if (context.isCompact) {
      // No celular: botões em grade de 2 colunas.
      return LayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.maxWidth - 10) / 2;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final a in actions) SizedBox(width: width, child: a),
            ],
          );
        },
      );
    }
    return Wrap(spacing: 12, runSpacing: 12, children: actions);
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.primary = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final style = primary
        ? FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 22),
          )
        : FilledButton.styleFrom(
            backgroundColor: color.withValues(alpha: 0.10),
            foregroundColor: color,
            padding: const EdgeInsets.symmetric(horizontal: 22),
          );
    return FilledButton.icon(
      style: style,
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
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
    final info = _Section(
      title: 'Informações',
      icon: Icons.info_outline,
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.place_outlined,
            label: 'Endereço',
            value: '${place.address}\n${place.city}',
          ),
          if (place.openingHours != null)
            _InfoRow(
              icon: Icons.schedule,
              label: 'Horário',
              value: place.openingHours!,
            ),
          if (place.whatsapp != null)
            _InfoRow(
              icon: Icons.chat_outlined,
              label: 'WhatsApp',
              value: Links.formatPhone(place.whatsapp!),
              copyable: true,
            ),
          if (place.phone != null)
            _InfoRow(
              icon: Icons.call_outlined,
              label: 'Telefone',
              value: Links.formatPhone(place.phone!),
              copyable: true,
            ),
          if (place.email != null)
            _InfoRow(
              icon: Icons.mail_outline,
              label: 'E-mail',
              value: place.email!,
              copyable: true,
            ),
          if (place.website != null)
            _InfoRow(
              icon: Icons.language,
              label: 'Site',
              value: place.website!.replaceFirst(RegExp(r'^https?://'), ''),
            ),
        ],
      ),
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
    final about = _Section(
      title: 'Sobre o cadastro',
      icon: Icons.verified_outlined,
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
          if (place.photoCredit != null) ...[
            const SizedBox(height: 6),
            Text(
              'Foto: ${place.photoCredit}',
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ],
          const SizedBox(height: 8),
          const Text(
            'Horários e contatos podem mudar. Na dúvida, confirme no site '
            'oficial antes de ir.',
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
        ],
      ),
    );

    if (context.isCompact) {
      return Column(
        children: [
          service,
          const SizedBox(height: 16),
          info,
          const SizedBox(height: 16),
          features,
          const SizedBox(height: 16),
          about,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 7,
          child: Column(
            children: [service, const SizedBox(height: 24), features],
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          flex: 5,
          child: Column(children: [info, const SizedBox(height: 24), about]),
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.copyable = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool copyable;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: AppColors.indigo),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                SelectableText(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (copyable)
            IconButton(
              tooltip: 'Copiar',
              icon: const Icon(Icons.content_copy, size: 18),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: value));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text('$label copiado.')));
              },
            ),
        ],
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
