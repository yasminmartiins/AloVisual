import 'package:flutter/material.dart';

import '../models/glosa_line.dart';
import '../services/glosa_service.dart';

/// Texto do atendimento com o botão "Ver em Libras".
///
/// Primeiro clique: troca o português pelo quadro de Glosa em alto
/// contraste. Segundo clique: volta para o texto em português.
class LibrasDescription extends StatefulWidget {
  const LibrasDescription({super.key, required this.text});

  final String text;

  @override
  State<LibrasDescription> createState() => _LibrasDescriptionState();
}

class _LibrasDescriptionState extends State<LibrasDescription> {
  bool _showLibras = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.tonalIcon(
          onPressed: () => setState(() => _showLibras = !_showLibras),
          icon: Icon(_showLibras ? Icons.translate : Icons.sign_language),
          label: Text(_showLibras ? 'Ver em Português' : 'Ver em Libras'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        ),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _showLibras
              ? GlosaPanel(
                  key: const ValueKey('libras'),
                  lines: GlosaService.convert(widget.text),
                )
              : Container(
                  key: const ValueKey('portugues'),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFDCE3E6)),
                  ),
                  child: Text(widget.text,
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(height: 1.5)),
                ),
        ),
      ],
    );
  }
}

/// Quadro de alto contraste (fundo preto, rótulos amarelos, letras
/// grandes) com as linhas em Glosa.
class GlosaPanel extends StatelessWidget {
  const GlosaPanel({super.key, required this.lines});

  final List<GlosaLine> lines;

  static const _yellow = Color(0xFFFFD600);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Texto em estrutura de Libras (Glosa)',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _yellow, width: 3),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (lines.isEmpty)
              const Text('SEM TEXTO PARA MOSTRAR',
                  style: TextStyle(color: Colors.white, fontSize: 20)),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.icon, style: const TextStyle(fontSize: 28)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text.rich(
                        TextSpan(children: [
                          TextSpan(
                            text: line.content.isEmpty
                                ? line.label
                                : '${line.label}: ',
                            style: const TextStyle(color: _yellow),
                          ),
                          TextSpan(
                            text: line.content,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ]),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            const Text(
              'Glosa gerada automaticamente: uma aproximação da estrutura da Libras.',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
