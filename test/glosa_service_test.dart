import 'package:alo_visual/services/glosa_service.dart';
import 'package:flutter_test/flutter_test.dart';

List<String> glosa(String text) =>
    GlosaService.convert(text).map((l) => l.toString()).toList();

void main() {
  group('GlosaService', () {
    test('converte o exemplo do enunciado do projeto', () {
      expect(
        glosa('Para ser atendido nesta unidade, não é necessário ligar; '
            'basta enviar uma mensagem no WhatsApp da recepção e aguardar '
            'a chamada no painel.'),
        [
          '📍 LOCAL: UNIDADE ATENDIMENTO',
          '❌ LIGAÇÃO: NÃO PRECISAR',
          '💬 CHAMAR: WHATSAPP RECEPÇÃO MENSAGEM ENVIAR',
          '👀 ESPERAR: PAINEL VISUAL OLHAR',
        ],
      );
    });

    test('contexto de tempo vem antes e o rótulo não se repete', () {
      expect(
        glosa('O intérprete de Libras atende de segunda a sexta, das 8h às 14h.'),
        [
          '🤟 LIBRAS: SEGUNDA SEXTA INTÉRPRETE ATENDIMENTO',
          '🕐 HORÁRIO: 8H 14H',
        ],
      );
    });

    test('junta trechos seguidos com o mesmo tema', () {
      expect(glosa('Funciona de manhã, à tarde e à noite.'),
          ['🕐 HORÁRIO: MANHÃ FUNCIONAR · TARDE · NOITE']);
    });

    test('negação vira ❌ e o NÃO fica antes da ação', () {
      expect(glosa('Não é preciso falar com o atendente.'),
          ['❌ INFO: ATENDENTE NÃO PRECISAR FALAR']);
      expect(glosa('Entrada sem fila.'), ['❌ FILA: ENTRADA FILA NÃO']);
    });

    test('texto vazio ou só com conectivos não gera linhas', () {
      expect(glosa(''), isEmpty);
      expect(glosa('de para o a'), isEmpty);
    });

    test('ignora maiúsculas e acentos ao reconhecer palavras', () {
      expect(glosa('RECEPCAO no térreo'), ['📍 LOCAL: RECEPÇÃO TÉRREO']);
    });
  });
}
