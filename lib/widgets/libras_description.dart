import 'package:flutter/material.dart';

import '../models/glosa_line.dart';
import '../services/glosa_service.dart';
import '../services/libras_avatar_service.dart';
import '../theme/app_theme.dart';

/// Os três jeitos de ver o texto do atendimento.
enum Modo { portugues, libras, palavras }

/// Texto do atendimento com o seletor "Português | Ver em Libras |
/// Palavras-chave".
/// - Ver em Libras: o avatar do VLibras faz os sinais (precisa de internet).
///   Clicar de novo volta para o português.
/// - Palavras-chave: quadro gerado pelo GlosaService (funciona offline).
class LibrasDescription extends StatefulWidget {
  const LibrasDescription({super.key, required this.text});

  final String text;

  @override
  State<LibrasDescription> createState() => _LibrasDescriptionState();
}

class _LibrasDescriptionState extends State<LibrasDescription> {
  Modo _modo = Modo.portugues;
  bool _carregando = false;
  bool _avatarFuncionou = true;

  Future<void> _escolher(Modo modo) async {
    // Clicar em "Ver em Libras" de novo volta para o português.
    if (modo == Modo.libras && _modo == Modo.libras) modo = Modo.portugues;
    setState(() => _modo = modo);

    if (modo == Modo.libras) {
      setState(() => _carregando = true);
      final ok = await LibrasAvatarService.play(widget.text);
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _avatarFuncionou = ok;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final largo = context.isWide; // no celular: sem ícones e nomes curtos
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        SegmentedButton<Modo>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: Modo.portugues,
              icon: largo ? const Icon(Icons.notes) : null,
              label: const Text('Português'),
            ),
            ButtonSegment(
              value: Modo.libras,
              icon: largo ? const Icon(Icons.sign_language) : null,
              label: Text(largo ? 'Ver em Libras' : 'Libras'),
            ),
            ButtonSegment(
              value: Modo.palavras,
              icon: largo ? const Icon(Icons.view_agenda_outlined) : null,
              label: Text(largo ? 'Palavras-chave' : 'Resumo'),
            ),
          ],
          selected: {_modo},
          // Permite clicar de novo no botão já escolhido (chega um conjunto
          // vazio): assim "Ver em Libras" duas vezes volta ao português.
          emptySelectionAllowed: true,
          onSelectionChanged: (s) => _escolher(s.isEmpty ? _modo : s.first),
        ),
        switch (_modo) {
          Modo.portugues => Text(
            widget.text,
            style: const TextStyle(fontSize: 17, height: 1.6),
          ),
          Modo.libras => _avatarAviso(),
          Modo.palavras => GlosaPanel(lines: GlosaService.convert(widget.text)),
        },
      ],
    );
  }

  /// Mensagem enquanto o avatar aparece no canto da tela.
  Widget _avatarAviso() {
    final (icone, texto) = _carregando
        ? (
            Icons.hourglass_top,
            'Abrindo o avatar... na primeira vez pode demorar.',
          )
        : _avatarFuncionou
        ? (
            Icons.sign_language,
            'Olhe o canto da tela: o avatar do VLibras, tradutor oficial do Governo Federal, está fazendo os sinais.',
          )
        : (
            Icons.wifi_off,
            'O avatar precisa de internet e funciona no navegador. Veja as palavras-chave.',
          );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icone, color: AppColors.amber, size: 36),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

/// Quadro de palavras-chave em alto contraste: fundo escuro, rótulos em
/// amarelo e letras grandes. Linhas com negação ficam em vermelho.
class GlosaPanel extends StatelessWidget {
  const GlosaPanel({super.key, required this.lines});

  final List<GlosaLine> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF12111F),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.amber, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          for (final line in lines)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  line.negated ? Icons.block : line.topic.icon,
                  size: 32,
                  color: line.negated ? Colors.redAccent : AppColors.amber,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.negated
                            ? 'NÃO · ${line.topic.label}'
                            : line.topic.label,
                        style: TextStyle(
                          color: line.negated
                              ? Colors.redAccent
                              : AppColors.amber,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      Text(
                        line.content,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          if (lines.isEmpty)
            const Text('SEM TEXTO', style: TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
