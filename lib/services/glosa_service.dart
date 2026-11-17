import '../models/glosa_line.dart';

/// Converte um texto em português para uma estrutura visual inspirada na
/// Glosa (forma escrita usada para representar a sintaxe da Libras).
///
/// Funciona sem internet e sem vídeos: são regras simples aplicadas
/// frase por frase.
///
/// 1. O texto é dividido em trechos (por pontuação, vírgula, " e ", " mas ").
/// 2. Em cada trecho tiramos artigos, preposições e conectivos
///    ("o", "de", "para", "basta"...), que a Glosa não usa.
/// 3. Os verbos voltam para o infinitivo ("aguarde" → ESPERAR) e algumas
///    palavras viram sinônimos mais diretos ("necessário" → PRECISAR).
/// 4. A ordem fica: LUGAR/CANAL → OBJETO → NÃO → AÇÃO, como na Libras,
///    em que o contexto vem antes e o verbo vai para o fim.
/// 5. Cada trecho recebe um tema com ícone (CHAMAR, ESPERAR, LOCAL...).
///    Se o trecho tem negação ("não", "sem", "nunca"), a linha é marcada
///    como negada e aparece em vermelho na tela.
///
/// Exemplo:
///   "Para ser atendido nesta unidade, não é necessário ligar; basta
///    enviar uma mensagem no WhatsApp da recepção e aguardar a chamada
///    no painel."
/// vira:
///   LOCAL:   UNIDADE ATENDIMENTO
///   LIGAÇÃO: NÃO PRECISAR            (linha negada)
///   CHAMAR:  WHATSAPP RECEPÇÃO MENSAGEM ENVIAR
///   ESPERAR: PAINEL VISUAL OLHAR
///
/// É uma aproximação didática, não uma tradução feita por intérprete.
class GlosaService {
  GlosaService._();

  /// Converte o texto inteiro em linhas de Glosa.
  static List<GlosaLine> convert(String text) {
    final lines = <GlosaLine>[];
    for (final clause in _splitClauses(text)) {
      final line = _convertClause(clause);
      if (line == null) continue;

      // Dois trechos seguidos com o mesmo tema viram uma linha só.
      if (lines.isNotEmpty &&
          lines.last.topic == line.topic &&
          lines.last.negated == line.negated) {
        final previous = lines.removeLast();
        lines.add(
          GlosaLine(
            topic: line.topic,
            negated: line.negated,
            content: [
              previous.content,
              line.content,
            ].where((c) => c.isNotEmpty).join(' · '),
          ),
        );
      } else {
        lines.add(line);
      }
    }
    return lines;
  }

  // ---------------------------------------------------------------------
  // Passo 1: dividir em trechos
  // ---------------------------------------------------------------------

  static final _clauseSeparator = RegExp(
    r'[.;!?\n]+|,|\s+e\s+|\s+mas\s+|\s+porém\s+',
    caseSensitive: false,
  );

  static List<String> _splitClauses(String text) => text
      .split(_clauseSeparator)
      .map((c) => c.trim())
      .where((c) => c.isNotEmpty)
      .toList();

  // ---------------------------------------------------------------------
  // Passos 2 a 5: converter um trecho
  // ---------------------------------------------------------------------

  static final _wordRegex = RegExp(r'[\p{L}\p{N}]+', unicode: true);

  static GlosaLine? _convertClause(String clause) {
    final words = _wordRegex
        .allMatches(clause)
        .map((m) => m.group(0)!)
        .toList();

    var negated = false;
    final normalizedWords = <String>[];
    final contexts = <String>[];
    final objects = <String>[];
    final verbs = <String>[];

    for (final word in words) {
      final key = _normalize(word);
      normalizedWords.add(key);

      if (_negations.contains(key)) {
        negated = true;
        continue;
      }
      if (_stopwords.contains(key)) continue;

      final entry = _lexicon[key] ?? _guess(word, key);
      final target = switch (entry.kind) {
        _Kind.context => contexts,
        _Kind.object => objects,
        _Kind.verb => verbs,
      };
      final alreadyUsed = {
        ...contexts,
        ...objects,
        ...verbs,
      }.expand((g) => g.split(' ')).toSet();
      if (!entry.glosa.split(' ').every(alreadyUsed.contains)) {
        target.add(entry.glosa);
      }
    }

    final topic = _topics.firstWhere(
      (t) => normalizedWords.any(t.matches),
      orElse: () => _defaultTopic,
    );

    // A palavra que já aparece no rótulo não precisa repetir no conteúdo.
    for (final list in [contexts, objects, verbs]) {
      list.removeWhere(topic.absorbs.contains);
    }
    if (topic.extraVerb != null && !verbs.contains(topic.extraVerb)) {
      verbs.add(topic.extraVerb!);
    }

    final parts = [...contexts, ...objects, if (negated) 'NÃO', ...verbs];
    if (parts.isEmpty && topic == _defaultTopic) return null;

    return GlosaLine(
      topic: topic.topic,
      negated: negated,
      content: parts.join(' '),
    );
  }

  /// Palavra que não está no dicionário: verbos no infinitivo (-ar, -er,
  /// -ir) vão para o fim; números e horários ("8h") são contexto; o resto
  /// vira objeto, escrito em caixa alta.
  static _Entry _guess(String word, String key) {
    final upper = word.toUpperCase();
    if (RegExp(r'\d').hasMatch(key)) return _Entry(upper, _Kind.context);
    if (key.length >= 4 && RegExp(r'(ar|er|ir)$').hasMatch(key)) {
      return _Entry(upper, _Kind.verb);
    }
    return _Entry(upper, _Kind.object);
  }

  /// Minúsculas e sem acento, para comparar palavras ("Recepção" → "recepcao").
  static String _normalize(String word) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const to = 'aaaaaeeeeiiiiooooouuuuc';
    final buffer = StringBuffer();
    for (final char in word.toLowerCase().split('')) {
      final index = from.indexOf(char);
      buffer.write(index == -1 ? char : to[index]);
    }
    return buffer.toString();
  }

  // ---------------------------------------------------------------------
  // Dicionários (todas as chaves em minúsculas e sem acento)
  // ---------------------------------------------------------------------

  static const _negations = {
    'nao',
    'nunca',
    'sem',
    'nenhum',
    'nenhuma',
    'jamais',
  };

  /// Artigos, preposições, conectivos e palavras de ligação.
  static const _stopwords = {
    'a',
    'o',
    'as',
    'os',
    'um',
    'uma',
    'uns',
    'umas',
    'de',
    'do',
    'da',
    'dos',
    'das',
    'em',
    'no',
    'na',
    'nos',
    'nas',
    'num',
    'numa',
    'nesta',
    'neste',
    'nessa',
    'nesse',
    'nestas',
    'nestes',
    'para',
    'pra',
    'pro',
    'por',
    'pelo',
    'pela',
    'pelos',
    'pelas',
    'com',
    'ao',
    'aos',
    'que',
    'se',
    'e',
    'ou',
    'ser',
    'sao',
    'esta',
    'estao',
    'estar',
    'foi',
    'sera',
    'seja',
    'basta',
    'apenas',
    'so',
    'somente',
    'tambem',
    'ja',
    'la',
    'aqui',
    'muito',
    'muita',
    'mais',
    'bem',
    'ele',
    'ela',
    'eles',
    'elas',
    'seu',
    'sua',
    'seus',
    'suas',
    'voce',
    'voces',
    'lhe',
    'isso',
    'isto',
    'este',
    'essa',
    'esse',
    'cada',
    'onde',
    'quando',
    'como',
    'caso',
    'entao',
    'sempre',
    'mesmo',
    'assim',
    'porque',
    'pois',
    'logo',
    'favor',
    'qualquer',
    'todo',
    'toda',
    'todos',
    'todas',
    'ate',
    'apos',
  };

  static const _lexicon = <String, _Entry>{
    // Ações (verbos voltam para o infinitivo)
    'atendido': _Entry('ATENDIMENTO', _Kind.verb),
    'atendida': _Entry('ATENDIMENTO', _Kind.verb),
    'atendidos': _Entry('ATENDIMENTO', _Kind.verb),
    'atendidas': _Entry('ATENDIMENTO', _Kind.verb),
    'atender': _Entry('ATENDIMENTO', _Kind.verb),
    'atende': _Entry('ATENDIMENTO', _Kind.verb),
    'atendem': _Entry('ATENDIMENTO', _Kind.verb),
    'atendimento': _Entry('ATENDIMENTO', _Kind.verb),
    'necessario': _Entry('PRECISAR', _Kind.verb),
    'necessaria': _Entry('PRECISAR', _Kind.verb),
    'preciso': _Entry('PRECISAR', _Kind.verb),
    'precisa': _Entry('PRECISAR', _Kind.verb),
    'precisam': _Entry('PRECISAR', _Kind.verb),
    'precisar': _Entry('PRECISAR', _Kind.verb),
    'enviar': _Entry('ENVIAR', _Kind.verb),
    'envie': _Entry('ENVIAR', _Kind.verb),
    'envia': _Entry('ENVIAR', _Kind.verb),
    'mandar': _Entry('ENVIAR', _Kind.verb),
    'mande': _Entry('ENVIAR', _Kind.verb),
    'aguardar': _Entry('ESPERAR', _Kind.verb),
    'aguarde': _Entry('ESPERAR', _Kind.verb),
    'aguarda': _Entry('ESPERAR', _Kind.verb),
    'esperar': _Entry('ESPERAR', _Kind.verb),
    'espere': _Entry('ESPERAR', _Kind.verb),
    'ligar': _Entry('LIGAR', _Kind.verb),
    'ligue': _Entry('LIGAR', _Kind.verb),
    'liga': _Entry('LIGAR', _Kind.verb),
    'ligacao': _Entry('LIGAR', _Kind.verb),
    'telefonar': _Entry('LIGAR', _Kind.verb),
    'olhar': _Entry('OLHAR', _Kind.verb),
    'olhe': _Entry('OLHAR', _Kind.verb),
    'observar': _Entry('OLHAR', _Kind.verb),
    'observe': _Entry('OLHAR', _Kind.verb),
    'acompanhar': _Entry('OLHAR', _Kind.verb),
    'acompanhe': _Entry('OLHAR', _Kind.verb),
    'chegar': _Entry('CHEGAR', _Kind.verb),
    'chegue': _Entry('CHEGAR', _Kind.verb),
    'pegar': _Entry('PEGAR', _Kind.verb),
    'pegue': _Entry('PEGAR', _Kind.verb),
    'retirar': _Entry('PEGAR', _Kind.verb),
    'retire': _Entry('PEGAR', _Kind.verb),
    'mostrar': _Entry('MOSTRAR', _Kind.verb),
    'mostre': _Entry('MOSTRAR', _Kind.verb),
    'apresentar': _Entry('MOSTRAR', _Kind.verb),
    'apresente': _Entry('MOSTRAR', _Kind.verb),
    'agendar': _Entry('AGENDAR', _Kind.verb),
    'agende': _Entry('AGENDAR', _Kind.verb),
    'agendamento': _Entry('AGENDAR', _Kind.verb),
    'marcar': _Entry('AGENDAR', _Kind.verb),
    'marque': _Entry('AGENDAR', _Kind.verb),
    'levar': _Entry('LEVAR', _Kind.verb),
    'leve': _Entry('LEVAR', _Kind.verb),
    'trazer': _Entry('LEVAR', _Kind.verb),
    'traga': _Entry('LEVAR', _Kind.verb),
    'pedir': _Entry('PEDIR', _Kind.verb),
    'peca': _Entry('PEDIR', _Kind.verb),
    'solicitar': _Entry('PEDIR', _Kind.verb),
    'solicite': _Entry('PEDIR', _Kind.verb),
    'escrever': _Entry('ESCREVER', _Kind.verb),
    'escreva': _Entry('ESCREVER', _Kind.verb),
    'digitar': _Entry('ESCREVER', _Kind.verb),
    'digite': _Entry('ESCREVER', _Kind.verb),
    'falar': _Entry('FALAR', _Kind.verb),
    'fale': _Entry('FALAR', _Kind.verb),
    'chamar': _Entry('CHAMAR', _Kind.verb),
    'chame': _Entry('CHAMAR', _Kind.verb),
    'chama': _Entry('CHAMAR', _Kind.verb),
    'chamam': _Entry('CHAMAR', _Kind.verb),
    'usar': _Entry('USAR', _Kind.verb),
    'use': _Entry('USAR', _Kind.verb),
    'utilize': _Entry('USAR', _Kind.verb),
    'ter': _Entry('TER', _Kind.verb),
    'tem': _Entry('TER', _Kind.verb),
    'possui': _Entry('TER', _Kind.verb),
    'ha': _Entry('TER', _Kind.verb),
    'existe': _Entry('TER', _Kind.verb),
    'pode': _Entry('PODER', _Kind.verb),
    'podem': _Entry('PODER', _Kind.verb),
    'consegue': _Entry('PODER', _Kind.verb),
    'funciona': _Entry('FUNCIONAR', _Kind.verb),
    'funcionam': _Entry('FUNCIONAR', _Kind.verb),
    'avise': _Entry('AVISAR', _Kind.verb),
    'pergunte': _Entry('PERGUNTAR', _Kind.verb),
    'pague': _Entry('PAGAR', _Kind.verb),
    'recebe': _Entry('RECEBER', _Kind.verb),
    'veja': _Entry('VER', _Kind.verb),
    'va': _Entry('IR', _Kind.verb),
    'entre': _Entry('ENTRAR', _Kind.verb),
    'ajuda': _Entry('AJUDAR', _Kind.verb),
    'explica': _Entry('EXPLICAR', _Kind.verb),

    // Lugares e canais (contexto: vêm primeiro)
    'unidade': _Entry('UNIDADE', _Kind.context),
    'posto': _Entry('POSTO', _Kind.context),
    'recepcao': _Entry('RECEPÇÃO', _Kind.context),
    'balcao': _Entry('BALCÃO', _Kind.context),
    'guiche': _Entry('GUICHÊ', _Kind.context),
    'entrada': _Entry('ENTRADA', _Kind.context),
    'portaria': _Entry('PORTARIA', _Kind.context),
    'sala': _Entry('SALA', _Kind.context),
    'andar': _Entry('ANDAR', _Kind.context),
    'predio': _Entry('PRÉDIO', _Kind.context),
    'local': _Entry('LOCAL', _Kind.context),
    'whatsapp': _Entry('WHATSAPP', _Kind.context),
    'zap': _Entry('WHATSAPP', _Kind.context),
    'wpp': _Entry('WHATSAPP', _Kind.context),
    'site': _Entry('SITE', _Kind.context),
    'aplicativo': _Entry('APLICATIVO', _Kind.context),
    'app': _Entry('APLICATIVO', _Kind.context),
    'mail': _Entry('E-MAIL', _Kind.context),
    'email': _Entry('E-MAIL', _Kind.context),
    'painel': _Entry('PAINEL VISUAL', _Kind.context),
    'tela': _Entry('TELA', _Kind.context),
    'totem': _Entry('TOTEM', _Kind.context),
    'segunda': _Entry('SEGUNDA', _Kind.context),
    'terca': _Entry('TERÇA', _Kind.context),
    'quarta': _Entry('QUARTA', _Kind.context),
    'quinta': _Entry('QUINTA', _Kind.context),
    'sexta': _Entry('SEXTA', _Kind.context),
    'sabado': _Entry('SÁBADO', _Kind.context),
    'domingo': _Entry('DOMINGO', _Kind.context),

    // Objetos com forma preferida
    'surdo': _Entry('SURDO', _Kind.object),
    'surda': _Entry('SURDO', _Kind.object),
    'surdos': _Entry('SURDO', _Kind.object),
    'surdas': _Entry('SURDO', _Kind.object),
    'mensagens': _Entry('MENSAGEM', _Kind.object),
    'chamada': _Entry('CHAMADA', _Kind.object),
    'luminosa': _Entry('LUMINOSA', _Kind.object),
    'luminoso': _Entry('LUMINOSO', _Kind.object),
  };

  /// Temas, em ordem de prioridade: o primeiro que combinar com alguma
  /// palavra do trecho define o ícone e o rótulo da linha.
  static final _topics = <_Topic>[
    _Topic(
      GlosaTopic.libras,
      {
        'interprete',
        'interpretes',
        'libras',
        'surdo',
        'surda',
        'surdos',
        'surdas',
      },
      absorbs: {'LIBRAS'},
    ),
    _Topic(
      GlosaTopic.chamar,
      {
        'whatsapp',
        'zap',
        'wpp',
        'mensagem',
        'mensagens',
        'texto',
        'sms',
        'chat',
        'mail',
        'email',
      },
      absorbs: {'CHAMAR'},
    ),
    _Topic(
      GlosaTopic.ligacao,
      {
        'ligar',
        'ligue',
        'liga',
        'ligacao',
        'ligacoes',
        'telefone',
        'telefonar',
        'telefonema',
      },
      absorbs: {'LIGAR'},
    ),
    _Topic(
      GlosaTopic.esperar,
      {
        'painel',
        'senha',
        'senhas',
        'luminosa',
        'luminoso',
        'tela',
        'monitor',
        'chamada',
      },
      absorbs: {'ESPERAR', 'CHAMADA'},
      extraVerb: 'OLHAR',
    ),
    _Topic(
      GlosaTopic.agendar,
      {'agendar', 'agende', 'agendamento', 'marcar', 'marque', 'consulta'},
      absorbs: {'AGENDAR'},
    ),
    _Topic(GlosaTopic.horario, {
      'horario',
      'horarios',
      'hora',
      'horas',
      'manha',
      'tarde',
      'noite',
      'segunda',
      'terca',
      'quarta',
      'quinta',
      'sexta',
      'sabado',
      'domingo',
      'feriado',
      'feriados',
    }, pattern: RegExp(r'^\d+h\d*$')),
    _Topic(GlosaTopic.documento, {
      'documento',
      'documentos',
      'rg',
      'cpf',
      'cartao',
      'carteirinha',
      'comprovante',
      'receita',
      'identidade',
    }),
    _Topic(GlosaTopic.fila, {
      'fila',
      'prioridade',
      'preferencial',
      'prioritario',
      'prioritaria',
    }),
    _Topic(GlosaTopic.local, {
      'unidade',
      'local',
      'endereco',
      'predio',
      'andar',
      'sala',
      'balcao',
      'guiche',
      'recepcao',
      'entrada',
      'portaria',
      'posto',
    }),
  ];

  static final _defaultTopic = _Topic(GlosaTopic.info, const {});
}

enum _Kind { context, object, verb }

class _Entry {
  final String glosa;
  final _Kind kind;
  const _Entry(this.glosa, this.kind);
}

class _Topic {
  final GlosaTopic topic;
  final Set<String> keywords;
  final RegExp? pattern;

  /// Glosas que somem do conteúdo porque o rótulo já diz isso.
  final Set<String> absorbs;

  /// Ação acrescentada no fim (ex.: no painel, a pessoa precisa OLHAR).
  final String? extraVerb;

  _Topic(
    this.topic,
    this.keywords, {
    this.pattern,
    this.absorbs = const {},
    this.extraVerb,
  });

  bool matches(String word) =>
      keywords.contains(word) || (pattern?.hasMatch(word) ?? false);
}
