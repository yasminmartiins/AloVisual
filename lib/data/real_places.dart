import '../models/place.dart';
import '../models/place_category.dart';

/// Locais reais com atendimento acessível para pessoas surdas.
///
/// Pesquisados em novembro de 2026 em sites oficiais e na imprensa (as
/// fontes estão no README, seção "Fontes dos dados"). Um recurso só foi
/// marcado quando alguma fonte o confirma; por isso nenhum local tem
/// "painel visual" marcado: não encontramos fonte que confirme.
///
/// Informações de atendimento mudam: o app sempre sugere conferir no
/// site oficial antes de ir.
List<Place> realPlaces({required int ownerId, required DateTime date}) {
  Place place({
    required String name,
    required PlaceCategory category,
    required String address,
    required String city,
    required String website,
    required bool libras,
    required bool texto,
    required String description,
  }) => Place(
    userId: ownerId,
    name: name,
    category: category,
    address: address,
    city: city,
    website: website,
    hasLibras: libras,
    hasTextService: texto,
    hasVisualPanel: false,
    description: description,
    createdAt: date,
    updatedAt: date,
  );

  return [
    place(
      name: 'INES – Instituto Nacional de Educação de Surdos',
      category: PlaceCategory.educacao,
      address: 'Rua das Laranjeiras, 232 - Laranjeiras',
      city: 'Rio de Janeiro - RJ',
      website: 'https://www.gov.br/ines/pt-br',
      libras: true,
      texto: true,
      description:
          'Escola pública federal de referência na educação de '
          'surdos. O atendimento é em português e Libras. Para visitar, '
          'preencha o formulário no site com uma semana de antecedência. '
          'Aguarde a confirmação por e-mail.',
    ),
    place(
      name: 'Pinacoteca de São Paulo – Pina Luz',
      category: PlaceCategory.cultura,
      address: 'Praça da Luz, 2 - Bom Retiro',
      city: 'São Paulo - SP',
      website: 'https://pinacoteca.org.br',
      libras: true,
      texto: true,
      description:
          'O museu tem visitas guiadas em Libras. Para grupos, '
          'agende pelo e-mail do educativo ou pelo site. Na exposição do '
          'acervo, use o QR Code para ver o videoguia em Libras.',
    ),
    place(
      name: 'Museu do Amanhã',
      category: PlaceCategory.cultura,
      address: 'Praça Mauá, 1 - Centro',
      city: 'Rio de Janeiro - RJ',
      website: 'https://museudoamanha.org.br',
      libras: true,
      texto: false,
      description:
          'Compre o ingresso pelo site. O museu tem atividades com '
          'acessibilidade em Libras, também nos fins de semana. Veja a '
          'programação no site para saber os horários.',
    ),
    place(
      name: 'Central de Libras – Prefeitura de Curitiba',
      category: PlaceCategory.servicoPublico,
      address: 'Rua Schiller, 159 - Cristo Rei',
      city: 'Curitiba - PR',
      website: 'https://pessoacomdeficiencia.curitiba.pr.gov.br',
      libras: true,
      texto: true,
      description:
          'Serviço gratuito da Prefeitura. Peça um intérprete pelo '
          'WhatsApp ou por e-mail da Central. O intérprete acompanha você na '
          'consulta ou no compromisso, presencial ou online.',
    ),
    place(
      name: 'Poupatempo Sé',
      category: PlaceCategory.servicoPublico,
      address: 'Praça do Carmo, s/n - Sé',
      city: 'São Paulo - SP',
      website: 'https://www.poupatempo.sp.gov.br',
      libras: true,
      texto: true,
      description:
          'Agende antes pelo site, pelo aplicativo ou pelo '
          'WhatsApp. No posto, avise o atendente que você é surdo. Ele chama '
          'um intérprete de Libras por videochamada.',
    ),
    place(
      name: 'InCor – Instituto do Coração (HC-FMUSP)',
      category: PlaceCategory.saude,
      address: 'Av. Dr. Enéas de Carvalho Aguiar, 44 - Cerqueira César',
      city: 'São Paulo - SP',
      website: 'https://www.incor.usp.br',
      libras: true,
      texto: false,
      description:
          'Hospital público especializado em coração. Na recepção, '
          'avise a equipe que você é surdo. Eles chamam um intérprete de '
          'Libras por videochamada.',
    ),
    place(
      name: 'CAIXA – Agência Sé',
      category: PlaceCategory.banco,
      address: 'Praça da Sé, 111 - Sé',
      city: 'São Paulo - SP',
      website: 'https://www.caixa.gov.br/libras',
      libras: true,
      texto: true,
      description:
          'Ao chegar, avise o atendente que você é surdo. Ele abre '
          'uma videochamada com um intérprete de Libras no celular ou tablet. '
          'Para dúvidas, use o WhatsApp oficial da CAIXA. O serviço vale '
          'para todas as agências.',
    ),
    place(
      name: 'il Sordo Gelateria – Treze de Julho',
      category: PlaceCategory.comercio,
      address: 'Rua Cristóvão de Barros, 90 - Treze de Julho',
      city: 'Aracaju - SE',
      website: 'https://ilsordo.com',
      libras: true,
      texto: true,
      description:
          'Gelateria com atendentes surdos. Faça o pedido em '
          'Libras, com gestos ou escrevendo. Na loja, vídeos na TV ensinam '
          'sinais básicos para pedir.',
    ),
  ];
}
