/// Turns whatever link was pasted into a URL that Image.network can show.
/// Normal image links are returned unchanged; Google Drive share links
/// (file/d/<id>/view, open?id=<id>, uc?id=<id>) become direct image links.
String normalizeImageUrl(String input) {
  final url = input.trim();
  if (url.isEmpty) return '';

  if (url.contains('drive.google.com') || url.contains('docs.google.com')) {
    final match = RegExp(r'/d/([a-zA-Z0-9_-]+)').firstMatch(url) ??
        RegExp(r'[?&]id=([a-zA-Z0-9_-]+)').firstMatch(url);
    if (match != null) {
      return 'https://drive.google.com/thumbnail?id=${match.group(1)}&sz=w1000';
    }
  }
  return url;
}

/// Only secure web links are accepted (Android blocks plain http by default).
bool isValidImageUrl(String input) {
  final uri = Uri.tryParse(input.trim());
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
}