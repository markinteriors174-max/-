class PcmPhotoBrandingData {
  static const String defaultYoutube = 'https://www.youtube.com/@PerimeteCeilingmasters';
  static const String defaultFacebook = 'https://www.facebook.com/share/1A8m5yFFt6/';
  static const String defaultInstagram = 'https://www.instagram.com/premiumceilingmasters?avpt=bXd6c3dpNGpnamZn';
  static const String defaultEmail = 'markinteriors174@gmail.com';
  static const String defaultPhone = '9383406185';

  final String companyName;
  final String phoneNumber;
  final String email;
  final bool youtubeEnabled;
  final String youtubeUrl;
  final bool facebookEnabled;
  final String facebookUrl;
  final bool instagramEnabled;
  final String instagramUrl;

  const PcmPhotoBrandingData({
    this.companyName = 'PCM WAYANAD',
    this.phoneNumber = defaultPhone,
    this.email = defaultEmail,
    this.youtubeEnabled = true,
    this.youtubeUrl = defaultYoutube,
    this.facebookEnabled = true,
    this.facebookUrl = defaultFacebook,
    this.instagramEnabled = true,
    this.instagramUrl = defaultInstagram,
  });

  static String normalizeYoutube(String? raw) {
    final s = (raw ?? '').trim();
    if (s.isEmpty) return defaultYoutube;
    final l = s.toLowerCase();
    if (l.contains('perimeteceilingmasters') || l == '@perimeteceilingmasters' || l == 'https://youtube.com' || l == 'https://www.youtube.com') {
      return defaultYoutube;
    }
    return s;
  }

  static String normalizeFacebook(String? raw) {
    final s = (raw ?? '').trim();
    if (s.isEmpty) return defaultFacebook;
    final l = s.toLowerCase();
    if (l == 'https://facebook.com' || l == 'https://www.facebook.com' || l == 'pcm wayanad' || l == 'https://www.facebook.com/share/1a8m5yfft6') {
      return defaultFacebook;
    }
    return s;
  }

  static String normalizeInstagram(String? raw) {
    final s = (raw ?? '').trim();
    if (s.isEmpty) return defaultInstagram;
    final l = s.toLowerCase();
    if (l == '@premiumceilingmasters' || l == 'https://instagram.com/premiumceilingmasters' || l == 'https://www.instagram.com/premiumceilingmasters' || l == 'https://instagram.com') {
      return defaultInstagram;
    }
    return s;
  }

  String get qrPayload {
    final digits = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    return 'https://pcm-wayanad-portal.vercel.app/?tel=${digits.isNotEmpty ? digits : defaultPhone}';
  }
}
