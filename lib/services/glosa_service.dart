import '../models/glosa_line.dart';

/// Gera as "palavras-chave" do botão Ver em Libras, sem internet.
///
/// Usa regras simples, inspiradas na Glosa (forma escrita da Libras):
/// 1. divide o texto em trechos (pontuação, vírgula, " e ", " mas ");
/// 2. tira artigos e preposições ("o", "de", "para"...);
/// 3. troca palavras pela forma da Libras ("aguarde" -> ESPERAR);
/// 4. ordena: LUGAR -> OBJETO -> NÃO -> AÇÃO (o verbo vai para o fim);
/// 5. dá um tema com ícone a cada trecho (LOCAL, CHAMAR, ESPERAR...).
///
/// Exemplo: "Não é necessário ligar; envie uma mensagem no WhatsApp."
///   (não) LIGAÇÃO: NÃO PRECISAR
///   CHAMAR: WHATSAPP MENSAGEM ENVIAR
///
/// Para ensinar uma palavra nova, acrescente-a nas listas lá embaixo.
class GlosaService {
  static List<GlosaLine> convert(String text) {
    final lines = <GlosaLine>[];
    final trechos = text.split(RegExp(r'[.;!?\n,]+|\s+e\s+|\s+mas\s+'));

    for (final trecho in trechos) {
      final line = _convertTrecho(trecho);
      if (line == null) continue;

      // Dois trechos seguidos com o mesmo tema viram uma linha só.
      final last = lines.isEmpty ? null : lines.last;
      if (last != null &&
          last.topic == line.topic &&
          last.negated == line.negated) {
        lines[lines.length - 1] = GlosaLine(
          line.topic,
          '${last.content} · ${line.content}',
          negated: line.negated,
        );
      } else {
        lines.add(line);
      }
    }
    return lines;
  }

  static GlosaLine? _convertTrecho(String trecho) {
    final words = RegExp(
      r'[\p{L}\p{N}]+',
      unicode: true,
    ).allMatches(trecho).map((m) => m.group(0)!).toList();
    final keys = words.map(_normalize).toList();

    var negated = false;
    final lugares = <String>[], objetos = <String>[], acoes = <String>[];

    // Acrescenta na lista sem repetir palavras que já apareceram no trecho.
    final usadas = <String>{};
    void add(List<String> lista, String glosa) {
      if (usadas.containsAll(glosa.split(' '))) return;
      lista.add(glosa);
      usadas.addAll(glosa.split(' '));
    }

    for (var i = 0; i < words.length; i++) {
      final key = keys[i];
      if (_negacoes.contains(key)) {
        negated = true;
      } else if (_ignorar.contains(key)) {
        continue;
      } else if (_acoes.containsKey(key)) {
        add(acoes, _acoes[key]!);
      } else if (_lugares.containsKey(key)) {
        add(lugares, _lugares[key]!);
      } else if (RegExp(r'\d').hasMatch(key)) {
        add(lugares, words[i].toUpperCase()); // horários, ex.: 8H
      } else if (key.length >= 4 && RegExp(r'(ar|er|ir)$').hasMatch(key)) {
        add(acoes, words[i].toUpperCase()); // verbo desconhecido
      } else {
        add(objetos, _objetos[key] ?? words[i].toUpperCase());
      }
    }

    // O primeiro tema que tiver alguma palavra do trecho vence.
    final tema = _temas.firstWhere(
      (t) =>
          keys.any(t.palavras.contains) ||
          (t.topic == GlosaTopic.horario &&
              keys.any((k) => RegExp(r'^\d+h').hasMatch(k))),
      orElse: () => _semTema,
    );

    // Palavra que já está no rótulo não precisa se repetir.
    for (final lista in [lugares, objetos, acoes]) {
      lista.removeWhere(tema.esconder.contains);
    }
    if (tema.acaoExtra != null) add(acoes, tema.acaoExtra!);

    final partes = [...lugares, ...objetos, if (negated) 'NÃO', ...acoes];
    if (partes.isEmpty && tema == _semTema) return null;
    return GlosaLine(tema.topic, partes.join(' '), negated: negated);
  }

  /// Minúsculas e sem acento: "Recepção" -> "recepcao".
  static String _normalize(String word) {
    const com = 'áàâãéêíóôõúüç', sem = 'aaaaeeiooouuc';
    return word.toLowerCase().split('').map((c) {
      final i = com.indexOf(c);
      return i == -1 ? c : sem[i];
    }).join();
  }

  // ===================== DICIONÁRIOS (palavras sem acento) =====================

  static final _negacoes = _set('nao nunca sem nenhum nenhuma jamais');

  /// Artigos, preposições e conectivos: a Glosa não usa.
  static final _ignorar = _set(
    'a o as os um uma uns umas de do da dos das em no na nos nas num numa '
    'nesta neste nessa nesse para pra pro por pelo pela pelos pelas com ao '
    'aos que se e ou ser sao esta estao estar foi seja basta apenas so '
    'somente tambem ja la aqui muito mais bem ele ela eles elas seu sua '
    'seus suas voce lhe isso isto este essa esse cada onde quando como '
    'caso entao sempre mesmo assim porque pois logo favor todo toda todos '
    'todas ate apos',
  );

  /// Ações (vão para o fim). FORMA DA LIBRAS: palavras em português.
  static final _acoes = _dicionario({
    'ATENDIMENTO': 'atendido atendida atender atende atendem atendimento',
    'PRECISAR': 'necessario necessaria preciso precisa precisam precisar',
    'ENVIAR': 'enviar envie envia mandar mande',
    'ESPERAR': 'aguardar aguarde aguarda esperar espere',
    'LIGAR': 'ligar ligue liga ligacao telefonar',
    'OLHAR': 'olhar olhe observar observe acompanhar acompanhe',
    'CHEGAR': 'chegar chegue',
    'PEGAR': 'pegar pegue retirar retire',
    'MOSTRAR': 'mostrar mostre apresentar apresente',
    'AGENDAR': 'agendar agende agendamento marcar marque',
    'LEVAR': 'levar leve trazer traga',
    'PEDIR': 'pedir peca solicitar solicite',
    'ESCREVER': 'escrever escreva digitar digite',
    'FALAR': 'falar fale',
    'CHAMAR': 'chamar chame chama chamam',
    'USAR': 'usar use utilize',
    'TER': 'ter tem possui ha existe',
    'PODER': 'pode podem consegue',
    'FUNCIONAR': 'funciona funcionam',
    'AVISAR': 'avise',
    'VER': 'veja',
  });

  /// Lugares, canais e dias (vêm primeiro).
  static final _lugares = _dicionario({
    'UNIDADE': 'unidade',
    'POSTO': 'posto',
    'RECEPÇÃO': 'recepcao',
    'BALCÃO': 'balcao',
    'GUICHÊ': 'guiche',
    'ENTRADA': 'entrada',
    'SALA': 'sala',
    'PRÉDIO': 'predio',
    'LOCAL': 'local',
    'WHATSAPP': 'whatsapp zap wpp',
    'SITE': 'site',
    'APLICATIVO': 'aplicativo app',
    'E-MAIL': 'email mail',
    'PAINEL VISUAL': 'painel',
    'TELA': 'tela',
    'SEGUNDA': 'segunda',
    'TERÇA': 'terca',
    'QUARTA': 'quarta',
    'QUINTA': 'quinta',
    'SEXTA': 'sexta',
    'SÁBADO': 'sabado',
    'DOMINGO': 'domingo',
  });

  /// Objetos com uma forma preferida (os outros só viram MAIÚSCULAS).
  static final _objetos = _dicionario({
    'SURDO': 'surdo surda surdos surdas',
    'MENSAGEM': 'mensagens',
  });

  /// Temas, em ordem de prioridade.
  static final _temas = [
    _Tema(
      GlosaTopic.libras,
      'interprete interpretes libras surdo surda surdos surdas',
      esconder: 'LIBRAS',
    ),
    _Tema(
      GlosaTopic.chamar,
      'whatsapp zap wpp mensagem mensagens texto sms chat email mail',
      esconder: 'CHAMAR',
    ),
    _Tema(
      GlosaTopic.ligacao,
      'ligar ligue liga ligacao telefone telefonar',
      esconder: 'LIGAR',
    ),
    _Tema(
      GlosaTopic.esperar,
      'painel senha senhas luminosa luminoso tela monitor chamada',
      esconder: 'ESPERAR CHAMADA',
      acaoExtra: 'OLHAR',
    ),
    _Tema(
      GlosaTopic.agendar,
      'agendar agende agendamento marcar marque consulta',
      esconder: 'AGENDAR',
    ),
    _Tema(
      GlosaTopic.horario,
      'horario horarios hora horas manha tarde noite segunda terca quarta quinta sexta sabado domingo feriado',
    ),
    _Tema(
      GlosaTopic.documento,
      'documento documentos rg cpf cartao comprovante receita identidade',
    ),
    _Tema(GlosaTopic.fila, 'fila prioridade preferencial'),
    _Tema(
      GlosaTopic.local,
      'unidade local endereco predio andar sala balcao guiche recepcao entrada posto',
    ),
  ];

  static final _semTema = _Tema(GlosaTopic.info, '');

  static Set<String> _set(String palavras) => palavras.split(' ').toSet();

  /// {'ENVIAR': 'enviar envie'} -> {'enviar': 'ENVIAR', 'envie': 'ENVIAR'}
  static Map<String, String> _dicionario(Map<String, String> grupos) => {
    for (final grupo in grupos.entries)
      for (final palavra in grupo.value.split(' ')) palavra: grupo.key,
  };
}

/// Um tema: as palavras que o ativam, o que esconder do conteúdo (porque o
/// rótulo já diz) e uma ação extra (no painel, a pessoa precisa OLHAR).
class _Tema {
  _Tema(this.topic, String palavras, {String esconder = '', this.acaoExtra})
    : palavras = palavras.split(' ').toSet(),
      esconder = esconder.split(' ').toSet();

  final GlosaTopic topic;
  final Set<String> palavras;
  final Set<String> esconder;
  final String? acaoExtra;
}
