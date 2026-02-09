import 'dart:typed_data';

/// Result of persona generation including profile image
class AgentPersonaResult {
  final String username;
  final String personaDescription;
  final Uint8List? profileImageData;
  final String? profileImageMimeType;
  final String? fallbackImageUrl; // Unsplash fallback URL

  const AgentPersonaResult({
    required this.username,
    required this.personaDescription,
    this.profileImageData,
    this.profileImageMimeType,
    this.fallbackImageUrl,
  });

  bool get hasImage => profileImageData != null && profileImageData!.isNotEmpty;
  bool get hasFallbackUrl => fallbackImageUrl != null && fallbackImageUrl!.isNotEmpty;
}
