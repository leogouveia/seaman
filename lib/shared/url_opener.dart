import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [uri] with the desktop's default handler, returning whether it was
/// handed over successfully. Injected so widgets can be tested without
/// launching anything.
typedef UrlOpener = Future<bool> Function(Uri uri);

/// [UrlOpener] backed by `url_launcher` (xdg-open or the desktop portal on
/// Linux). Callers are responsible for only passing URIs they validated.
Future<bool> openWithDesktop(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  }
}
