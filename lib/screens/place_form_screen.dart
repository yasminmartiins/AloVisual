import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/accessibility_feature.dart';
import '../models/place.dart';
import '../models/place_category.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../utils/validators.dart';
import '../widgets/form_widgets.dart';
import '../widgets/place_widgets.dart';

/// Formulário para CRIAR um local novo ou EDITAR um existente.
/// Se [place] vier preenchido é edição; se vier null é cadastro novo.
class PlaceFormScreen extends StatefulWidget {
  const PlaceFormScreen({super.key, this.place});

  final Place? place;

  @override
  State<PlaceFormScreen> createState() => _PlaceFormScreenState();
}

class _PlaceFormScreenState extends State<PlaceFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Um controller por campo de texto, já com o valor atual (na edição).
  late final _nome = TextEditingController(text: widget.place?.name);
  late final _endereco = TextEditingController(text: widget.place?.address);
  late final _cidade = TextEditingController(text: widget.place?.city);
  late final _capacidade = TextEditingController(
    text: widget.place?.capacity?.toString(),
  );
  late final _site = TextEditingController(text: widget.place?.website);
  late final _whatsapp = TextEditingController(text: widget.place?.whatsapp);
  late final _telefone = TextEditingController(text: widget.place?.phone);
  late final _email = TextEditingController(text: widget.place?.email);
  late final _horario = TextEditingController(text: widget.place?.openingHours);
  late final _descricao = TextEditingController(
    text: widget.place?.description,
  );

  late PlaceCategory? _categoria = widget.place?.category;
  late final Set<AccessibilityFeature> _recursos = {...?widget.place?.features};
  late Uint8List? _foto = widget.place?.photo;

  /// Abre a galeria (no navegador, o seletor de arquivos). A imagem é
  /// reduzida para no máximo 1280 px para o banco não ficar pesado.
  Future<void> _escolherFoto() async {
    final arquivo = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
    );
    if (arquivo != null) {
      final bytes = await arquivo.readAsBytes();
      setState(() => _foto = bytes);
    }
  }

  /// Texto do campo, ou null se ficou vazio (para os campos opcionais).
  String? _opcional(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  /// Monta o local com o que está na tela.
  Place _montarLocal() {
    final antigo = widget.place;
    return Place(
      id: antigo?.id,
      userId: antigo?.userId ?? AuthService.instance.currentUser?.id ?? 0,
      name: _nome.text.trim(),
      category: _categoria ?? PlaceCategory.outro,
      address: _endereco.text.trim(),
      city: _cidade.text.trim(),
      capacity: int.tryParse(_capacidade.text.trim()),
      website: _opcional(_site),
      whatsapp: _opcional(_whatsapp),
      phone: _opcional(_telefone),
      email: _opcional(_email),
      openingHours: _opcional(_horario),
      photo: _foto,
      // A foto que veio com o app só continua se o usuário não trocou.
      imageAsset: _foto == null ? antigo?.imageAsset : null,
      photoCredit: _foto == null ? antigo?.photoCredit : null,
      hasLibras: _recursos.contains(AccessibilityFeature.libras),
      hasTextService: _recursos.contains(AccessibilityFeature.texto),
      hasVisualPanel: _recursos.contains(AccessibilityFeature.painel),
      description: _descricao.text.trim(),
      createdAt: antigo?.createdAt ?? DateTime.now(),
    );
  }

  /// CREATE (novo) ou UPDATE (edição).
  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) {
      return; // mostra os erros nos campos
    }
    final db = DatabaseService.instance;
    final local = _montarLocal();
    if (widget.place == null) {
      await db.insertPlace(local);
    } else {
      await db.updatePlace(local);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final preview = _montarLocal(); // usado para mostrar a foto atual

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.place == null ? 'Novo local' : 'Editar local'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionCard(
                      title: 'Sobre o local',
                      icon: Icons.storefront_outlined,
                      children: [
                        // Foto + botão para escolher/trocar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: SizedBox(
                            height: 160,
                            child: PlaceImage(place: preview),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _escolherFoto,
                          icon: const Icon(Icons.add_photo_alternate_outlined),
                          label: const Text('Escolher foto'),
                        ),
                        _campo(
                          _nome,
                          'Nome do estabelecimento',
                          'Ex.: Hospital Municipal Central',
                          validator: (v) =>
                              Validators.required(v, 'o nome', min: 3),
                        ),
                        DropdownButtonFormField<PlaceCategory>(
                          initialValue: _categoria,
                          decoration: const InputDecoration(
                            labelText: 'Categoria',
                          ),
                          validator: (v) =>
                              v == null ? 'Escolha uma categoria.' : null,
                          items: [
                            for (final c in PlaceCategory.values)
                              DropdownMenuItem(value: c, child: Text(c.label)),
                          ],
                          onChanged: (c) => setState(() => _categoria = c),
                        ),
                        _campo(
                          _endereco,
                          'Endereço',
                          'Rua, número - bairro',
                          validator: (v) =>
                              Validators.required(v, 'o endereço', min: 5),
                        ),
                        _campo(
                          _cidade,
                          'Cidade',
                          'Ex.: São Paulo - SP',
                          validator: (v) =>
                              Validators.required(v, 'a cidade', min: 3),
                        ),
                        _campo(
                          _capacidade,
                          'Capacidade máxima de pessoas',
                          'Ex.: 150',
                          teclado: TextInputType.number,
                          validator: (v) =>
                              Validators.positiveNumber(v, 'a capacidade'),
                        ),
                      ],
                    ),
                    SectionCard(
                      title: 'Contatos e horário (opcional)',
                      icon: Icons.contact_phone_outlined,
                      children: [
                        _campo(
                          _whatsapp,
                          'WhatsApp',
                          '(11) 91234-5678',
                          validator: Validators.optionalPhone,
                        ),
                        _campo(
                          _telefone,
                          'Telefone',
                          '(11) 3123-4567',
                          validator: Validators.optionalPhone,
                        ),
                        _campo(
                          _email,
                          'E-mail',
                          'atendimento@exemplo.com.br',
                          validator: Validators.optionalEmail,
                        ),
                        _campo(
                          _site,
                          'Site oficial',
                          'www.exemplo.gov.br',
                          validator: Validators.optionalWebsite,
                        ),
                        _campo(
                          _horario,
                          'Horário de funcionamento',
                          'Ex.: Segunda a sexta, das 8h às 17h',
                        ),
                      ],
                    ),
                    SectionCard(
                      title: 'Recursos de acessibilidade',
                      icon: Icons.accessibility_new,
                      children: [
                        // FormField para validar junto com o resto: pelo menos 1 recurso.
                        FormField<Set<AccessibilityFeature>>(
                          validator: (_) => _recursos.isEmpty
                              ? 'Marque pelo menos um recurso.'
                              : null,
                          builder: (field) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final recurso in AccessibilityFeature.values)
                                CheckboxListTile(
                                  value: _recursos.contains(recurso),
                                  secondary: Icon(
                                    recurso.icon,
                                    color: recurso.color,
                                  ),
                                  title: Text(recurso.label),
                                  subtitle: Text(recurso.hint),
                                  onChanged: (marcado) => setState(() {
                                    marcado!
                                        ? _recursos.add(recurso)
                                        : _recursos.remove(recurso);
                                  }),
                                ),
                              if (field.hasError)
                                Text(
                                  field.errorText!,
                                  style: const TextStyle(color: Colors.red),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SectionCard(
                      title: 'Como funciona o atendimento',
                      icon: Icons.record_voice_over_outlined,
                      children: [
                        _campo(
                          _descricao,
                          'Descrição',
                          'Ex.: Não é preciso ligar. Envie uma mensagem no WhatsApp da recepção.',
                          linhas: 4,
                          validator: (v) => Validators.required(
                            v,
                            'como funciona o atendimento',
                            min: 10,
                          ),
                        ),
                        const Text(
                          'Esse texto aparece no "Ver em Libras". Frases curtas funcionam melhor.',
                        ),
                      ],
                    ),
                    FilledButton.icon(
                      onPressed: _salvar,
                      icon: const Icon(Icons.check),
                      label: Text(
                        widget.place == null
                            ? 'Cadastrar local'
                            : 'Salvar alterações',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Campo de texto padrão do formulário.
  Widget _campo(
    TextEditingController controller,
    String label,
    String dica, {
    String? Function(String?)? validator,
    int linhas = 1,
    TextInputType? teclado, // ex.: TextInputType.number abre o teclado numérico
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: linhas,
      keyboardType: teclado,
      decoration: InputDecoration(
        labelText: label,
        hintText: dica,
        alignLabelWithHint: true,
      ),
    );
  }
}
