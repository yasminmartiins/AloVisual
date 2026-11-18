import 'package:alo_visual/services/glosa_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// Testa as palavras-chave (GlosaService). Cada linha vira um texto como
/// "LOCAL: UNIDADE ATENDIMENTO"; linhas com negação começam com "(não)".
List<String> glosa(String texto) =>
    GlosaService.convert(texto).map((linha) => linha.toString()).toList();

void main() {
  test('exemplo do projeto', () {
    expect(
      glosa(
        'Para ser atendido nesta unidade, não é necessário ligar; basta '
        'enviar uma mensagem no WhatsApp da recepção e aguardar a chamada no painel.',
      ),
      [
        'LOCAL: UNIDADE ATENDIMENTO',
        '(não) LIGAÇÃO: NÃO PRECISAR',
        'CHAMAR: WHATSAPP RECEPÇÃO MENSAGEM ENVIAR',
        'ESPERAR: PAINEL VISUAL OLHAR',
      ],
    );
  });

  test('horário e intérprete', () {
    expect(
      glosa('O intérprete de Libras atende de segunda a sexta, das 8h às 14h.'),
      ['LIBRAS: SEGUNDA SEXTA INTÉRPRETE ATENDIMENTO', 'HORÁRIO: 8H 14H'],
    );
  });

  test('trechos seguidos com o mesmo tema viram uma linha', () {
    expect(glosa('Funciona de manhã, à tarde e à noite.'), [
      'HORÁRIO: MANHÃ FUNCIONAR · TARDE · NOITE',
    ]);
  });

  test('texto vazio não gera linhas', () {
    expect(glosa(''), isEmpty);
  });
}
