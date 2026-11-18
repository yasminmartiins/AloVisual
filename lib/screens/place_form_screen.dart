import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/accessibility_feature.dart';
import '../models/place.dart';
import '../models/place_category.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/glosa_service.dart';
import '../services/libras_avatar_service.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../utils/validators.dart';
import '../widgets/libras_description.dart';
import '../widgets/place_image.dart';

/// Formulário para criar (CREATE) ou editar (UPDATE) um local.
/// Se [place] vier preenchido, é edição; se vier null, é cadastro novo.
///
/// No notebook, ao lado do formulário, aparecem a foto e a prévia das
/// palavras-chave, atualizadas enquanto a pessoa preenche.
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
  late final TextEditingController _whatsappController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _hoursController;
  late final TextEditingController _descriptionController;

  PlaceCategory? _category;
  late final Set<AccessibilityFeature> _features;

  /// Foto escolhida pelo usuário (bytes). Começa com a foto atual.
  Uint8List? _photo;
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
    _whatsappController = TextEditingController(text: place?.whatsapp);
    _phoneController = TextEditingController(text: place?.phone);
    _emailController = TextEditingController(text: place?.email);
    _hoursController = TextEditingController(text: place?.openingHours);
    _descriptionController = TextEditingController(text: place?.description);
    _category = place?.category;
    _features = {...?place?.features};
    _photo = place?.photo;
  }

  @override
  void dispose() {
    for (final c in [
      _nameController,
      _addressController,
      _cityController,
      _websiteController,
      _whatsappController,
      _phoneController,
      _emailController,
      _hoursController,
      _descriptionController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Abre a galeria (ou o seletor de arquivos no navegador). A imagem é
  /// reduzida para no máximo 1280 px, para o banco não ficar pesado.
  Future<void> _pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      setState(() => _photo = bytes);
    } catch (e) {
      debugPrint('Erro ao escolher foto: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir a foto.')),
      );
    }
  }

  String? _optional(TextEditingController c) {
    final value = c.text.trim();
    return value.isEmpty ? null : value;
  }

  /// Monta o Place com o que está nos campos (também usado na prévia).
  Place _currentPlace() {
    final now = DateTime.now();
    final original = widget.place;
    return Place(
      id: original?.id,
      userId: original?.userId ?? AuthService.instance.currentUser?.id ?? 0,
      name: _nameController.text.trim(),
      category: _category ?? PlaceCategory.outro,
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      website: _optional(_websiteController),
      whatsapp: _optional(_whatsappController),
      phone: _optional(_phoneController),
      email: _optional(_emailController),
      openingHours: _optional(_hoursController),
      photo: _photo,
      // A foto do app só continua se o usuário não escolheu outra.
      imageAsset: _photo == null ? original?.imageAsset : null,
      photoCredit: _photo == null ? original?.photoCredit : null,
      hasLibras: _features.contains(AccessibilityFeature.libras),
      hasTextService: _features.contains(AccessibilityFeature.texto),
      hasVisualPanel: _features.contains(AccessibilityFeature.painel),
      description: _descriptionController.text.trim(),
      createdAt: original?.createdAt ?? now,
      updatedAt: now,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final db = DatabaseService.instance;
    final place = _currentPlace();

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

  /// Mostra o texto digitado no avatar do VLibras.
  Future<void> _testAvatar() async {
    final ok = await LibrasAvatarService.play(_descriptionController.text);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'O avatar precisa de internet e funciona no navegador.',
          ),
        ),
      );
    }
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
              _PhotoPicker(
                preview: _currentPlace(),
                onPick: _pickPhoto,
                onRemove: _photo == null
                    ? null
                    : () => setState(() => _photo = null),
              ),
              SizedBox(height: gap),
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
            title: 'Contatos e horário',
            subtitle:
                'Tudo opcional. O WhatsApp vira um botão na página do local.',
            children: [
              _ResponsivePair(
                gap: gap,
                first: TextFormField(
                  controller: _whatsappController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: Validators.optionalPhone,
                  decoration: const InputDecoration(
                    labelText: 'WhatsApp',
                    hintText: '(11) 91234-5678',
                    prefixIcon: Icon(Icons.chat_outlined),
                  ),
                ),
                second: TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: Validators.optionalPhone,
                  decoration: const InputDecoration(
                    labelText: 'Telefone',
                    hintText: '(11) 3123-4567',
                    prefixIcon: Icon(Icons.call_outlined),
                  ),
                ),
              ),
              SizedBox(height: gap),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: Validators.optionalEmail,
                decoration: const InputDecoration(
                  labelText: 'E-mail de atendimento',
                  hintText: 'atendimento@exemplo.com.br',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
              ),
              SizedBox(height: gap),
              TextFormField(
                controller: _hoursController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Horário de funcionamento',
                  hintText: 'Ex.: Segunda a sexta, das 8h às 17h',
                  prefixIcon: Icon(Icons.schedule),
                ),
              ),
            ],
          ),
          SizedBox(height: gap),
          _FormSection(
            step: 3,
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
            step: 4,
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
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: _testAvatar,
                    icon: const Icon(Icons.sign_language),
                    label: const Text('Testar no avatar'),
                  ),
                  if (showPreviewButton)
                    TextButton.icon(
                      onPressed: _previewLibras,
                      icon: const Icon(Icons.view_agenda_outlined),
                      label: const Text('Ver palavras-chave'),
                    ),
                ],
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
          'Prévia das palavras-chave',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        const Text(
          'Atualiza enquanto você escreve a etapa 4.',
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

/// Área da foto: mostra a foto atual (ou a arte da categoria) e os
/// botões para escolher ou remover.
class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({
    required this.preview,
    required this.onPick,
    required this.onRemove,
  });

  final Place preview;
  final VoidCallback onPick;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 170,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PlaceImage(place: preview, iconSize: 48),
            Container(color: Colors.black.withValues(alpha: 0.25)),
            Center(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: onPick,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.ink,
                    ),
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(
                      preview.hasImage ? 'Trocar foto' : 'Adicionar foto',
                    ),
                  ),
                  if (onRemove != null)
                    FilledButton.icon(
                      onPressed: onRemove,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.black54,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Remover'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
