import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Ondas decorativas (assets/svg/waves.svg) dos cabeçalhos em degradê.
/// Lembram o "alô" se espalhando de forma visual. São só enfeite, por
/// isso ficam fora da leitura de tela.
class Waves extends StatelessWidget {
  const Waves({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Opacity(
        opacity: 0.28,
        child: SvgPicture.asset('assets/svg/waves.svg', width: width),
      ),
    );
  }
}
