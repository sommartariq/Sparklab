import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class Support{
  Future<void> openWhatsAppGroup(BuildContext context) async {
  final Uri url = Uri.parse('https://chat.whatsapp.com/KJuWm2he21aB8qcKKi08yk');
  if (await canLaunchUrl(url)) {
    await launchUrl(url, mode: LaunchMode.externalApplication);
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not open WhatsApp')),
    );
  }
}

}