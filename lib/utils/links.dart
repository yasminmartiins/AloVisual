import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/place.dart';
import 'validators.dart';

/// Links que abrem outros apps: WhatsApp, mapa, e-mail e site.
class Links {
  Links._();

  /// wa.me/55DDDNUMERO com uma mensagem pronta.
  static Uri whatsapp(String number, {String? message}) {
    var digits = Validators.onlyDigits(number);
    if (!digits.startsWith('55') || digits.length <= 11) digits = '55$digits';
    return Uri.https('wa.me', '/$digits', {'text': ?message});
  }

  /// Mensagem que já avisa que a pessoa é surda e prefere texto.
  static String whatsappMessage(Place place) =>
      'Olá! Encontrei o ${place.name} no AlôVisual. Sou uma pessoa surda '
      'e prefiro ser atendida por mensagem de texto.';

  /// Busca o endereço no Google Maps (rota a partir de onde a pessoa está).
  static Uri map(Place place) => Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': '${place.name}, ${place.address}, ${place.city}',
  });

  static Uri email(String address, {String? subject}) => Uri(
    scheme: 'mailto',
    path: address,
    // encodeComponent (e não queryParameters) para o espaço não virar "+".
    query: subject == null ? null : 'subject=${Uri.encodeComponent(subject)}',
  );

  static Uri website(String url) {
    final trimmed = url.trim();
    return Uri.parse(trimmed.startsWith('http') ? trimmed : 'https://$trimmed');
  }

  /// Abre o link fora do app; avisa se não conseguir.
  static Future<void> open(BuildContext context, Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o link.')),
      );
    }
  }

  /// Telefone no formato (11) 91234-5678.
  static String formatPhone(String number) {
    var d = Validators.onlyDigits(number);
    // 0800 / 4004: números nacionais, sem DDD.
    if (d.startsWith('0800') && d.length == 11) {
      return '${d.substring(0, 4)} ${d.substring(4, 7)} ${d.substring(7)}';
    }
    if (d.startsWith('55') && d.length > 11) d = d.substring(2);
    if (d.length == 11) {
      return '(${d.substring(0, 2)}) ${d.substring(2, 7)}-${d.substring(7)}';
    }
    if (d.length == 10) {
      return '(${d.substring(0, 2)}) ${d.substring(2, 6)}-${d.substring(6)}';
    }
    return number;
  }
}
