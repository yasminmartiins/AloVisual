import 'package:flutter/material.dart';

import '../models/accessibility_feature.dart';
import '../models/place.dart';
import '../models/place_category.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/glosa_service.dart';
import '../utils/validators.dart';
import '../widgets/libras_description.dart';

/// Formulário para criar (CREATE) ou editar (UPDATE) um local.
/// Se [place] vier preenchido, é edição; se vier null, é cadastro novo.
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
    _descriptionController = TextEditingController(text: place?.description);
    _category = place?.category;
    _features = {...?place?.features};
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final db = DatabaseService.instance;
    final now = DateTime.now();
    final userId = AuthService.instance.currentUser!.id!;

    final place = Place(
      id: widget.place?.id,
      userId: widget.place?.userId ?? userId,
      name: _nameController.text.trim(),
      category: _category!,
      address: _addressController.text.trim(),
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
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Não foi possível salvar. Tente de novo.')));
    }
  }

  void _previewLibras() {
    final text = _descriptionController.text.trim();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Prévia do "Ver em Libras"',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              GlosaPanel(lines: GlosaService.convert(text)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar local' : 'Novo local')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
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
                const SizedBox(height: 16),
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
                        child: Row(children: [
                          Icon(c.icon, size: 20),
                          const SizedBox(width: 8),
                          Text(c.label),
                        ]),
                      ),
                  ],
                  onChanged: (v) => setState(() => _category = v),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _addressController,
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.minLength(v, 5, field: 'o endereço'),
                  decoration: const InputDecoration(
                    labelText: 'Endereço',
                    hintText: 'Ex.: Av. Brasil, 1500 - Centro',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Recursos de acessibilidade',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const Text('Marque tudo o que o local oferece.'),
                const SizedBox(height: 8),
                // As caixas de seleção ficam dentro de um FormField para
                // serem validadas junto com os outros campos do Form.
                FormField<Set<AccessibilityFeature>>(
                  initialValue: _features,
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Marque pelo menos um recurso de acessibilidade.'
                      : null,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final feature in AccessibilityFeature.values)
                        CheckboxListTile(
                          value: _features.contains(feature),
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: feature.color,
                          title: Text('${feature.emoji}  ${feature.label}'),
                          onChanged: (checked) {
                            checked == true
                                ? _features.add(feature)
                                : _features.remove(feature);
                            field.didChange({..._features});
                          },
                        ),
                      if (field.hasError)
                        Text(field.errorText!,
                            style: TextStyle(color: theme.colorScheme.error)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 4,
                  maxLines: 8,
                  maxLength: 500,
                  validator: (v) =>
                      Validators.minLength(v, 10, field: 'como funciona o atendimento'),
                  decoration: const InputDecoration(
                    labelText: 'Como funciona o atendimento',
                    hintText: 'Ex.: Não é preciso ligar. Envie uma mensagem no '
                        'WhatsApp da recepção e aguarde a chamada no painel.',
                    helperText: 'Este texto aparece no botão "Ver em Libras".',
                    helperMaxLines: 2,
                    alignLabelWithHint: true,
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _previewLibras,
                    icon: const Icon(Icons.sign_language),
                    label: const Text('Pré-visualizar em Libras'),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 3))
                      : const Icon(Icons.check),
                  label: Text(_isEditing ? 'Salvar alterações' : 'Cadastrar local'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
