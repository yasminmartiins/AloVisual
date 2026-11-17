import 'package:flutter/material.dart';

import '../models/glosa_line.dart';
import '../services/glosa_service.dart';
import '../theme/app_theme.dart';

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
        _LibrasToggle(
          showLibras: _showLibras,
          onChanged: (value) => setState(() => _showLibras = value),
        ),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          switchInCurve: Curves.easeOut,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SizeTransition(sizeFactor: animation, child: child),
          ),
          child: _showLibras
              ? GlosaPanel(
                  key: const ValueKey('libras'),
                  lines: GlosaService.convert(widget.text),
                )
              : Container(
                  key: const ValueKey('portugues'),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    widget.text,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(fontSize: 17, height: 1.6),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Botão de duas posições: "Português" | "Ver em Libras".
class _LibrasToggle extends StatelessWidget {
  const _LibrasToggle({required this.showLibras, required this.onChanged});

  final bool showLibras;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          _option(
            selected: !showLibras,
            icon: Icons.notes,
            label: 'Português',
            onTap: () => onChanged(false),
            selectedColor: Colors.white,
            selectedText: AppColors.ink,
          ),
          _option(
            selected: showLibras,
            icon: Icons.sign_language,
            label: 'Ver em Libras',
            onTap: () => onChanged(!showLibras),
            selectedColor: AppColors.indigoDark,
            selectedText: AppColors.amber,
          ),
        ],
      ),
    );
  }

  Widget _option({
    required bool selected,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color selectedColor,
    required Color selectedText,
  }) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 46,
            decoration: BoxDecoration(
              color: selected ? selectedColor : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected ? selectedText : AppColors.muted,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected ? selectedText : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Quadro de alto contraste (fundo escuro, palavras-chave amarelas,
/// letras grandes) com as linhas em Glosa.
class GlosaPanel extends StatelessWidget {
  const GlosaPanel({super.key, required this.lines, this.dense = false});

  final List<GlosaLine> lines;

  /// Versão menor, usada na vitrine da tela de login.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final contentSize = dense ? 15.0 : 21.0;

    return Semantics(
      label: 'Texto em estrutura de Libras (Glosa)',
      child: Container(
        padding: EdgeInsets.all(dense ? 16 : 22),
        decoration: BoxDecoration(
          color: const Color(0xFF12111F),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.amber, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.sign_language,
                  color: AppColors.amber,
                  size: dense ? 16 : 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'LIBRAS · GLOSA',
                  style: TextStyle(
                    color: AppColors.amber,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    fontSize: dense ? 11 : 13,
                  ),
                ),
              ],
            ),
            SizedBox(height: dense ? 10 : 16),
            if (lines.isEmpty)
              const Text(
                'SEM TEXTO PARA MOSTRAR',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            for (final line in lines)
              Padding(
                padding: EdgeInsets.symmetric(vertical: dense ? 5 : 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TopicIcon(line: line, size: dense ? 32 : 44),
                    SizedBox(width: dense ? 10 : 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            line.negated ? 'NÃO · ${line.label}' : line.label,
                            style: TextStyle(
                              color: line.negated
                                  ? const Color(0xFFFF8787)
                                  : AppColors.amber,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                              fontSize: dense ? 11 : 13,
                            ),
                          ),
                          if (line.content.isNotEmpty)
                            Text(
                              line.content,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: contentSize,
                                letterSpacing: 0.6,
                                height: 1.3,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            if (!dense) ...[
              const SizedBox(height: 10),
              const Text(
                'Gerado automaticamente: uma aproximação da estrutura da Libras.',
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TopicIcon extends StatelessWidget {
  const _TopicIcon({required this.line, required this.size});

  final GlosaLine line;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = line.negated ? const Color(0xFFFF6B6B) : AppColors.amber;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(size * 0.3),
            ),
            child: Icon(
              line.topic.icon,
              size: size * 0.55,
              color: const Color(0xFF12111F),
            ),
          ),
          if (line.negated)
            Positioned(
              right: -4,
              bottom: -4,
              child: Container(
                padding: const EdgeInsets.all(1),
                decoration: const BoxDecoration(
                  color: Color(0xFF12111F),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.block, size: size * 0.38, color: color),
              ),
            ),
        ],
      ),
    );
  }
}
