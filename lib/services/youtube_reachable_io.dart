import 'dart:io';

/// Wirft eine Exception, wenn YouTube nicht erreichbar ist.
Future<void> reachYoutube() => InternetAddress.lookup('www.youtube.com');
