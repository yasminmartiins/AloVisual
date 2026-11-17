import 'package:flutter/material.dart';

import '../models/accessibility_feature.dart';
import '../models/place.dart';
import '../models/place_category.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/glosa_service.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../utils/validators.dart';
import '../widgets/libras_description.dart';

/// Formulário para criar (CREATE) ou editar (UPDATE) um local.
/// Se [place] vier preenchido, é edição; se vier null, é cadastro novo.
///
/// No notebook, ao lado do formulário, aparece a prévia do "Ver em
/// Libras", atualizada enquanto a pessoa digita.
class PlaceFormScreen extends StatefulWidget {
  const PlaceFormScreen({super.key, this.place});

  final Place? place;

  @override
  State<PlaceFormScreen> createState() => _PlaceFormScreenState();
}

class _PlaceFormScreenState extends State<PlaceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _websiteController;
  late final TextEditingController _descriptionController;

  PlaceCategory? _category;
  late final Set<AccessibilityFeature> _features;
  bool _saving = false;

  bool get _isEditing => widget.place != null;

  @override
  void initState() {
    super.initState();
    final place = widget.place;
    _nameController = TextEditingController(text: place?.name);
    _addressController = TextEditingController(text: place?.address);
    _cityController = TextEditingController(text: place?.city);
    _websiteController = TextEditingController(text: place?.website);
    _descriptionController = TextEditingController(text: place?.description);
    _category = place?.category;
    _features = {...?place?.features};
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _websiteController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final db = DatabaseService.instance;
    final now = DateTime.now();
    final userId = AuthService.instance.currentUser!.id!;
    final website = _websiteController.text.trim();

    final place = Place(
      id: widget.place?.id,
      userId: widget.place?.userId ?? userId,
      name: _nameController.text.trim(),
      category: _category!,
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      website: website.isEmpty ? null : website,
      hasLibras: _features.contains(AccessibilityFeature.libras),
      hasTextService: _features.contains(AccessibilityFeature.texto),
      hasVisualPanel: _features.contains(AccessibilityFeature.painel),
      description: _descriptionController.text.trim(),
      createdAt: widget.place?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      if (_isEditing) {
        final changed = await db.updatePlace(place);
        if (changed == 0) throw StateError('sem permissão');
      } else {
        await db.insertPlace(place);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      debugPrint('Erro ao salvar local: $e');
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar. Tente de novo.'),
        ),
      );
    }
  }

  void _previewLibras() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: GlosaPanel(
            lines: GlosaService.convert(_descriptionController.text.trim()),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = context.isExpanded;
    final form = _buildForm(context, showPreviewButton: !wide);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar local' : 'Novo local'),
        leading: IconButton(
          tooltip: 'Fechar',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: wide
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: form),
                    SizedBox(
                      width: 420,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(0, 8, 32, 32),
                        child: _LivePreview(controller: _descriptionController),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : form,
    );
  }

  Widget _buildForm(BuildContext context, {required bool showPreviewButton}) {
    final compact = context.isCompact;
    final gap = compact ? 16.0 : 20.0;

    return Form(
      key: _formKey,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          compact ? 16 : 32,
          8,
          compact ? 16 : 32,
          40,
        ),
        children: [
          _FormSection(
            step: 1,
            title: 'Sobre o local',
            children: [
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                validator: (v) => Validators.minLength(v, 3, field: 'o nome'),
                decoration: const InputDecoration(
                  labelText: 'Nome do estabelecimento',
                  hintText: 'Ex.: Hospital Municipal Central',
                ),
              ),
              SizedBox(height: gap),
              DropdownButtonFormField<PlaceCategory>(
                initialValue: _category,
                validator: (v) => v == null ? 'Escolha uma categoria.' : null,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  hintText: 'Escolha o tipo de lugar',
                ),
                items: [
                  for (final c in PlaceCategory.values)
                    DropdownMenuItem(
                      value: c,
                      child: Row(
                        children: [
                          Icon(c.icon, size: 20, color: c.color),
                          const SizedBox(width: 10),
                          Text(c.label),
                        ],
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _category = v),
              ),
              SizedBox(height: gap),
              // Endereço e cidade lado a lado quando há espaço.
              _ResponsivePair(
                gap: gap,
                first: TextFormField(
                  controller: _addressController,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      Validators.minLength(v, 5, field: 'o endereço'),
                  decoration: const InputDecoration(
                    labelText: 'Endereço',
                    hintText: 'Rua, número - bairro',
                    prefixIcon: Icon(Icons.place_outlined),
                  ),
                ),
                second: TextFormField(
                  controller: _cityController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  validator: (v) =>
                      Validators.minLength(v, 3, field: 'a cidade'),
                  decoration: const InputDecoration(
                    labelText: 'Cidade',
                    hintText: 'Ex.: São Paulo - SP',
                  ),
                ),
              ),
              SizedBox(height: gap),
              TextFormField(
                controller: _websiteController,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.next,
                validator: Validators.optionalWebsite,
                decoration: const InputDecoration(
                  labelText: 'Site oficial (opcional)',
                  hintText: 'Ex.: www.exemplo.gov.br',
                  prefixIcon: Icon(Icons.link),
                ),
              ),
            ],
          ),
          SizedBox(height: gap),
          _FormSection(
            step: 2,
            title: 'Recursos de acessibilidade',
            subtitle: 'Marque tudo o que o local oferece.',
            children: [
              // As opções ficam dentro de um FormField para serem validadas
              // junto com os outros campos do Form.
              FormField<Set<AccessibilityFeature>>(
                initialValue: _features,
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Marque pelo menos um recurso de acessibilidade.'
                    : null,
                builder: (field) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final feature in AccessibilityFeature.values)
                      _FeatureOption(
                        feature: feature,
                        selected: _features.contains(feature),
                        onTap: () {
                          _features.contains(feature)
                              ? _features.remove(feature)
                              : _features.add(feature);
                          field.didChange({..._features});
                        },
                      ),
                    if (field.hasError)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          field.errorText!,
                          style: const TextStyle(color: AppColors.danger),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: gap),
          _FormSection(
            step: 3,
            title: 'Como funciona o atendimento',
            subtitle:
                'Frases curtas e diretas ficam melhores no "Ver em Libras".',
            children: [
              TextFormField(
                controller: _descriptionController,
                minLines: 4,
                maxLines: 8,
                maxLength: 500,
                validator: (v) => Validators.minLength(
                  v,
                  10,
                  field: 'como funciona o atendimento',
                ),
                decoration: const InputDecoration(
                  hintText:
                      'Ex.: Não é preciso ligar. Envie uma mensagem no '
                      'WhatsApp da recepção e aguarde a chamada no painel.',
                  alignLabelWithHint: true,
                ),
              ),
              if (showPreviewButton)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _previewLibras,
                    icon: const Icon(Icons.sign_language),
                    label: const Text('Pré-visualizar em Libras'),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check),
            label: Text(_isEditing ? 'Salvar alterações' : 'Cadastrar local'),
          ),
        ],
      ),
    );
  }
}

/// Cartão numerado de uma etapa do formulário.
class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.step,
    required this.title,
    this.subtitle,
    required this.children,
  });

  final int step;
  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(context.isCompact ? 18 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.indigo,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$step',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Dois campos lado a lado no notebook/tablet e empilhados no celular.
class _ResponsivePair extends StatelessWidget {
  const _ResponsivePair({
    required this.first,
    required this.second,
    required this.gap,
  });

  final Widget first;
  final Widget second;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (context.isCompact) {
      return Column(
        children: [
          first,
          SizedBox(height: gap),
          second,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: first),
        SizedBox(width: gap),
        Expanded(flex: 2, child: second),
      ],
    );
  }
}

/// Bloco selecionável de um recurso de acessibilidade.
class _FeatureOption extends StatelessWidget {
  const _FeatureOption({
    required this.feature,
    required this.selected,
    required this.onTap,
  });

  final AccessibilityFeature feature;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        checked: selected,
        label: feature.label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selected
                  ? feature.color.withValues(alpha: 0.08)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? feature.color : AppColors.outline,
                width: selected ? 2 : 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: selected
                        ? feature.color
                        : feature.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    feature.icon,
                    color: selected ? Colors.white : feature.color,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        feature.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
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
                Icon(
                  selected ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: selected ? feature.color : AppColors.outline,
                  size: 26,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Prévia ao vivo do "Ver em Libras" (notebook).
class _LivePreview extends StatelessWidget {
  const _LivePreview({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Prévia em Libras',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        const Text(
          'Atualiza enquanto você escreve a etapa 3.',
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 14),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) =>
              GlosaPanel(lines: GlosaService.convert(value.text)),
        ),
      ],
    );
  }
}
