import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
// import 'package:share_plus/share_plus.dart';

class SocialShareHelper {

  static Future<void> shareToFacebook(String link) async {
    final url = Uri.parse("https://www.facebook.com/sharer/sharer.php?u=$link");
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  static Future<void> shareToInstagram(String imagePath) async {
    final uri = Uri.parse("instagram://share");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      // await Share.shareXFiles([XFile(imagePath)]);
    }
  }

  static Future<void> shareToWhatsApp(String message) async {
    final uri = Uri.parse("whatsapp://send?text=${Uri.encodeComponent(message)}");
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}


