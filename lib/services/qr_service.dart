import 'dart:convert';
import 'package:crypto/crypto.dart';

/// 🔐 Generate unique QR token per user per event
String generateQR(String userId, String eventId) {
  final timestamp = DateTime.now().millisecondsSinceEpoch;

  final raw = "$userId|$eventId|$timestamp";

  /// 🔒 Hash the data (prevents readable tokens)
  final bytes = utf8.encode(raw);
  final hash = sha256.convert(bytes).toString();

  return hash;
}