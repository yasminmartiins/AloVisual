import 'package:flutter/material.dart';

import '../models/accessibility_feature.dart';
import '../models/place.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import '../utils/links.dart';
import '../widgets/form_widgets.dart';
import '../widgets/libras_description.dart';
import '../widgets/place_widgets.dart';

/// Página de um local: foto, botões (WhatsApp, rota, site, e-mail),
/// "Ver em Libras", informações e recursos.
/// Quem cadastrou vê também Editar e Excluir (UPDATE e DELETE do CRUD).
class PlaceDetailScreen extends StatefulWidget {
  const PlaceDetailScreen({super.key, required this.placeId});

  final int placeId;

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  Place? _place;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final place = await DatabaseService.instance.getPlace(widget.placeId);
    setState(() => _place = place);
  }

  Future<void> _editar() async {
    await Navigator.pushNamed(context, Routes.formulario, arguments: _place);
    _carregar(); // mostra as alterações
  }

  /// Exclui depois de confirmar.
  Future<void> _excluir() async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir local?'),
        content: Text('"${_place!.name}" será apagado e não dá para desfazer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;

    await DatabaseService.instance.deletePlace(
      _place!.id!,
      AuthService.instance.currentUser!.id!,
    );
    if (mounted) Navigator.pop(context); // volta para a tela inicial
  }

  @override
  Widget build(BuildContext context) {
    final place = _place;
    if (place == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final ehDono = place.userId == AuthService.instance.currentUser?.id;

    // Colunas de conteúdo: lado a lado no notebook, uma embaixo da outra no celular.
    final esquerda = [_atendimento(place), _recursos(place)];
    final direita = [_informacoes(place), _sobre(place)];

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (ehDono) ...[
            IconButton(
              tooltip: 'Editar',
              onPressed: _editar,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Excluir',
              onPressed: _excluir,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _foto(place),
                  const SizedBox(height: 16),
                  _botoes(place),
                  const SizedBox(height: 20),
                  if (context.isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: Column(children: esquerda)),
                        const SizedBox(width: 20),
                        Expanded(flex: 2, child: Column(children: direita)),
                      ],
                    )
                  else ...[
                    ...esquerda,
                    ...direita,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Foto grande com categoria, nome e cidade por cima.
  Widget _foto(Place place) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: context.isWide ? 340 : 240,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PlaceImage(place: place),
            // Escurece a parte de baixo para o texto branco ficar legível.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.category.label.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.amber,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    place.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    place.city,
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Botões de ação. Só aparecem os que o local tem (ex.: sem WhatsApp, sem botão).
  Widget _botoes(Place place) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        if (place.whatsapp != null)
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF128C7E),
            ),
            onPressed: () => Links.open(context, Links.whatsapp(place)),
            icon: const Icon(Icons.chat),
            label: const Text('WhatsApp'),
          ),
        FilledButton.tonalIcon(
          onPressed: () => Links.open(context, Links.map(place)),
          icon: const Icon(Icons.directions_outlined),
          label: const Text('Como chegar'),
        ),
        if (place.website != null)
          FilledButton.tonalIcon(
            onPressed: () => Links.open(context, Links.website(place.website!)),
            icon: const Icon(Icons.language),
            label: const Text('Site oficial'),
          ),
        if (place.email != null)
          FilledButton.tonalIcon(
            onPressed: () => Links.open(context, Links.email(place.email!)),
            icon: const Icon(Icons.mail_outline),
            label: const Text('E-mail'),
          ),
      ],
    );
  }

  Widget _atendimento(Place place) => SectionCard(
    title: 'Como funciona o atendimento',
    icon: Icons.record_voice_over_outlined,
    children: [LibrasDescription(text: place.description)],
  );

  /// Os 3 recursos com "Tem" ou "Não informado".
  Widget _recursos(Place place) => SectionCard(
    title: 'Recursos de acessibilidade',
    icon: Icons.accessibility_new,
    children: [
      for (final recurso in AccessibilityFeature.values)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            recurso.icon,
            color: place.has(recurso) ? recurso.color : AppColors.muted,
          ),
          title: Text(
            recurso.label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(recurso.hint),
          trailing: Text(
            place.has(recurso) ? 'Tem' : 'Não informado',
            style: TextStyle(
              color: place.has(recurso) ? recurso.color : AppColors.muted,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
    ],
  );

  /// Endereço, horário e contatos (só os que existem). Dá para copiar o texto.
  Widget _informacoes(Place place) => SectionCard(
    title: 'Informações',
    icon: Icons.info_outline,
    children: [
      _info(
        Icons.place_outlined,
        'Endereço',
        '${place.address}\n${place.city}',
      ),
      if (place.capacity != null)
        _info(
          Icons.groups_outlined,
          'Capacidade máxima',
          '${place.capacity} pessoas',
        ),
      if (place.openingHours != null)
        _info(Icons.schedule, 'Horário', place.openingHours!),
      if (place.whatsapp != null)
        _info(
          Icons.chat_outlined,
          'WhatsApp',
          Links.formatPhone(place.whatsapp!),
        ),
      if (place.phone != null)
        _info(Icons.call_outlined, 'Telefone', Links.formatPhone(place.phone!)),
      if (place.email != null)
        _info(Icons.mail_outline, 'E-mail', place.email!),
    ],
  );

  Widget _info(IconData icon, String titulo, String valor) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: AppColors.indigo),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: const TextStyle(color: AppColors.muted)),
            SelectableText(
              valor,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _sobre(Place place) {
    final data = place.createdAt;
    return SectionCard(
      title: 'Sobre o cadastro',
      icon: Icons.verified_outlined,
      children: [
        Text(
          'Cadastrado por ${place.ownerName} em ${data.day}/${data.month}/${data.year}.',
        ),
        if (place.photoCredit != null) Text('Foto: ${place.photoCredit}'),
        const Text(
          'Horários e contatos podem mudar. Confirme no site oficial antes de ir.',
          style: TextStyle(color: AppColors.muted),
        ),
      ],
    );
  }
}
