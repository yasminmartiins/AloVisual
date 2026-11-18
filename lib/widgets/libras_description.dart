import 'package:flutter/material.dart';

import '../models/glosa_line.dart';
import '../services/glosa_service.dart';
import '../services/libras_avatar_service.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';

enum _Mode { portugues, libras, palavras }

/// Texto do atendimento com três formas de ver:
///
/// - Português: o texto original.
/// - Ver em Libras: o avatar 3D do VLibras faz os sinais (precisa de
///   internet; aparece no canto da tela). Clicar de novo volta ao português.
/// - Palavras-chave: quadro de alto contraste gerado pelo GlosaService,
///   que funciona sem internet.
class LibrasDescription extends StatefulWidget {
  const LibrasDescription({super.key, required this.text});

  final String text;

  @override
  State<LibrasDescription> createState() => _LibrasDescriptionState();
}

class _LibrasDescriptionState extends State<LibrasDescription> {
  _Mode _mode = _Mode.portugues;
  bool _loading = false;
  bool? _avatarOk;

  void _select(_Mode mode) {
    // Clicar em "Ver em Libras" de novo volta para o português.
    if (mode == _Mode.libras && _mode == _Mode.libras) mode = _Mode.portugues;
    setState(() => _mode = mode);
    if (mode == _Mode.libras) _playAvatar();
  }

  Future<void> _playAvatar() async {
    if (!LibrasAvatarService.isAvailable) {
      setState(() => _avatarOk = false);
      return;
    }
    setState(() {
      _loading = true;
      _avatarOk = null;
    });
    final ok = await LibrasAvatarService.play(widget.text);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _avatarOk = ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Widget content = switch (_mode) {
      _Mode.portugues => Container(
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
      _Mode.libras => _AvatarPanel(
        key: const ValueKey('libras'),
        loading: _loading,
        ok: _avatarOk,
        onPlay: _playAvatar,
        onShowKeywords: () => _select(_Mode.palavras),
      ),
      _Mode.palavras => GlosaPanel(
        key: const ValueKey('palavras'),
        lines: GlosaService.convert(widget.text),
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ModeTabs(mode: _mode, onSelect: _select),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          switchInCurve: Curves.easeOut,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SizeTransition(sizeFactor: animation, child: child),
          ),
          child: content,
        ),
      ],
    );
  }
}

/// Seletor de três posições: Português | Ver em Libras | Palavras-chave.
class _ModeTabs extends StatelessWidget {
  const _ModeTabs({required this.mode, required this.onSelect});

  final _Mode mode;
  final ValueChanged<_Mode> onSelect;

  @override
  Widget build(BuildContext context) {
    final compact = context.isCompact;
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
            _Mode.portugues,
            Icons.notes,
            'Português',
            compact,
            Colors.white,
            AppColors.ink,
          ),
          _option(
            _Mode.libras,
            Icons.sign_language,
            compact ? 'Libras' : 'Ver em Libras',
            compact,
            AppColors.indigo,
            Colors.white,
          ),
          _option(
            _Mode.palavras,
            Icons.view_agenda_outlined,
            compact ? 'Resumo' : 'Palavras-chave',
            compact,
            AppColors.indigoDark,
            AppColors.amber,
          ),
        ],
      ),
    );
  }

  Widget _option(
    _Mode value,
    IconData icon,
    String label,
    bool compact,
    Color selectedColor,
    Color selectedText,
  ) {
    final selected = mode == value;
    final color = selected ? selectedText : AppColors.muted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: () => onSelect(value),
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
                Icon(icon, size: 19, color: color),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: color,
                      fontSize: compact ? 13.5 : 14.5,
                    ),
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

/// Painel do avatar: explica o que está acontecendo e permite repetir.
class _AvatarPanel extends StatelessWidget {
  const _AvatarPanel({
    super.key,
    required this.loading,
    required this.ok,
    required this.onPlay,
    required this.onShowKeywords,
  });

  final bool loading;
  final bool? ok;
  final VoidCallback onPlay;
  final VoidCallback onShowKeywords;

  @override
  Widget build(BuildContext context) {
    final failed = ok == false;
    final title = loading
        ? 'Abrindo o avatar...'
        : failed
        ? 'O avatar não abriu'
        : 'O avatar está sinalizando';
    final message = loading
        ? 'Na primeira vez pode levar alguns segundos.'
        : failed
        ? 'O avatar em Libras precisa de internet e funciona na versão '
              'para navegador. Veja as palavras-chave enquanto isso.'
        : 'Olhe o canto da tela: o avatar do VLibras, tradutor oficial '
              'do Governo Federal, faz os sinais em Libras.';

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: loading
                ? const Padding(
                    padding: EdgeInsets.all(18),
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: AppColors.amber,
                    ),
                  )
                : Icon(
                    failed ? Icons.wifi_off : Icons.sign_language,
                    color: AppColors.amber,
                    size: 34,
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (!failed)
                      FilledButton.icon(
                        onPressed: loading ? null : onPlay,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.amber,
                          foregroundColor: AppColors.indigoDark,
                          minimumSize: const Size(0, 44),
                        ),
                        icon: const Icon(Icons.replay),
                        label: const Text('Ver de novo'),
                      ),
                    OutlinedButton.icon(
                      onPressed: onShowKeywords,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                        minimumSize: const Size(0, 44),
                      ),
                      icon: const Icon(Icons.view_agenda_outlined),
                      label: const Text('Palavras-chave'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Quadro de alto contraste (fundo escuro, palavras-chave amarelas,
/// amarelos, letras grandes), gerado pelo GlosaService.
class GlosaPanel extends StatelessWidget {
  const GlosaPanel({super.key, required this.lines, this.dense = false});

  final List<GlosaLine> lines;

  /// Versão menor, usada na vitrine da tela de login.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final contentSize = dense ? 15.0 : 21.0;

    return Semantics(
      label: 'Palavras-chave do atendimento',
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
                  'PALAVRAS-CHAVE',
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
