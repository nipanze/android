import 'package:url_launcher/url_launcher.dart';

Future<bool> launchHostedCheckout(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);
