import 'dart:convert';
import 'package:flutter/material.dart';

/// A stored photo value can be either a regular https URL (legacy/manual
/// entry) or a base64 data URI (from in-app upload). This picks the right
/// ImageProvider for either case, or returns null so the caller can fall
/// back to an initials avatar.
ImageProvider? avatarImageProvider(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  if (trimmed.startsWith('data:')) {
    try {
      final base64Part = trimmed.split(',').last;
      return MemoryImage(base64Decode(base64Part));
    } catch (_) {
      return null;
    }
  }
  return NetworkImage(trimmed);
}
