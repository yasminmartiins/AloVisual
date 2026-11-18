import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/place.dart';

/// Links que abrem outros apps: WhatsApp, mapa, e-mail e site.
class Links {
  /// Conversa no WhatsApp (wa.me/55 + número) com uma mensagem pronta
  /// avisando que a pessoa é surda e prefere texto.
  static Uri whatsapp(Place place) {
    final number = place.whatsapp!.replaceAll(RegExp(r'\D'), '');
    final message =
        'Olá! Encontrei o ${place.name} no AlôVisual. Sou uma '
        'pessoa surda e prefiro ser atendida por mensagem de texto.';
    return Uri.https('wa.me', '/55$number', {'text': message});
  }

  /// Procura o local no Google Maps.
  static Uri map(Place place) => Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': '${place.name}, ${place.address}, ${place.city}',
  });

  static Uri email(String address) => Uri.parse('mailto:$address');

  static Uri website(String url) =>
      Uri.parse(url.startsWith('http') ? url : 'https://$url');

  /// Abre o link (em outra aba ou app); avisa se não conseguir.
  static Future<void> open(BuildContext context, Uri uri) async {
    if (!await launchUrl(uri) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o link.')),
      );
    }
  }

  /// Telefone legível: 41992558206 -> (41) 99255-8206.
  static String formatPhone(String phone) {
    final d = phone.replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('0800')) {
      return '0800 ${d.substring(4, 7)} ${d.substring(7)}';
    }
    if (d.length == 11) {
      return '(${d.substring(0, 2)}) ${d.substring(2, 7)}-${d.substring(7)}';
    }
    if (d.length == 10) {
      return '(${d.substring(0, 2)}) ${d.substring(2, 6)}-${d.substring(6)}';
    }
    return phone;
  }
}
