import 'hosted_checkout_launcher_stub.dart'
    if (dart.library.html) 'hosted_checkout_launcher_web.dart' as platform;

Future<bool> launchHostedCheckout(Uri uri) =>
    platform.launchHostedCheckout(uri);
