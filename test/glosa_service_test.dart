import 'package:alo_visual/models/glosa_line.dart';
import 'package:alo_visual/services/glosa_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// Resultado em texto: "TEMA: CONTEÚDO", com "(não) " na frente das
/// linhas negadas.
List<String> glosa(String text) =>
    GlosaService.convert(text).map((l) => l.toString()).toList();

void main() {
  group('GlosaService', () {
    test('converte o exemplo do enunciado do projeto', () {
      final lines = GlosaService.convert(
        'Para ser atendido nesta unidade, não é necessário ligar; '
        'basta enviar uma mensagem no WhatsApp da recepção e aguardar '
        'a chamada no painel.',
      );

      expect(lines, const [
        GlosaLine(topic: GlosaTopic.local, content: 'UNIDADE ATENDIMENTO'),
        GlosaLine(
          topic: GlosaTopic.ligacao,
          content: 'NÃO PRECISAR',
          negated: true,
        ),
        GlosaLine(
          topic: GlosaTopic.chamar,
          content: 'WHATSAPP RECEPÇÃO MENSAGEM ENVIAR',
        ),
        GlosaLine(topic: GlosaTopic.esperar, content: 'PAINEL VISUAL OLHAR'),
      ]);
    });

    test('contexto de tempo vem antes e o rótulo não se repete', () {
      expect(
        glosa(
          'O intérprete de Libras atende de segunda a sexta, das 8h às 14h.',
        ),
        ['LIBRAS: SEGUNDA SEXTA INTÉRPRETE ATENDIMENTO', 'HORÁRIO: 8H 14H'],
      );
    });

    test('junta trechos seguidos com o mesmo tema', () {
      expect(glosa('Funciona de manhã, à tarde e à noite.'), [
        'HORÁRIO: MANHÃ FUNCIONAR · TARDE · NOITE',
      ]);
    });

    test('negação marca a linha e o NÃO fica antes da ação', () {
      expect(glosa('Não é preciso falar com o atendente.'), [
        '(não) INFO: ATENDENTE NÃO PRECISAR FALAR',
      ]);
      expect(glosa('Entrada sem fila.'), ['(não) FILA: ENTRADA FILA NÃO']);
    });

    test('texto real do Poupatempo', () {
      expect(
        glosa(
          'No posto, avise o atendente que você é surdo. Ele chama um '
          'intérprete de Libras por videochamada.',
        ),
        [
          'LOCAL: POSTO',
          'LIBRAS: ATENDENTE SURDO AVISAR · INTÉRPRETE VIDEOCHAMADA CHAMAR',
        ],
      );
    });

    test('texto vazio ou só com conectivos não gera linhas', () {
      expect(glosa(''), isEmpty);
      expect(glosa('de para o a'), isEmpty);
    });

    test('ignora maiúsculas e acentos ao reconhecer palavras', () {
      expect(glosa('RECEPCAO no térreo'), ['LOCAL: RECEPÇÃO TÉRREO']);
    });
  });
}
