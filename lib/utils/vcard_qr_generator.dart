/// Utility class to generate vCard QR code data
class VCardQRGenerator {
  /// Generate vCard format string from UserProfile
  static String generateVCardData(dynamic profile) {
    final buffer = StringBuffer();

    buffer.writeln('BEGIN:VCARD');
    buffer.writeln('VERSION:3.0');

    // Name
    buffer.writeln('N:${profile.lastName};${profile.firstName};;;');
    buffer.writeln('FN:${profile.fullName}');

    // Organization and Title
    if (profile.organization != null || profile.jobTitle != null) {
      buffer.writeln('ORG:${profile.organization ?? ''}');
    }
    if (profile.jobTitle != null) {
      buffer.writeln('TITLE:${profile.jobTitle}');
    }

    // Phone
    if (profile.phoneNumber != null) {
      buffer.writeln('TEL;TYPE=CELL:${profile.phoneNumber}');
    }

    // Email
    if (profile.email != null) {
      buffer.writeln('EMAIL:${profile.email}');
    }

    // Website
    if (profile.website != null) {
      buffer.writeln('URL:${profile.website}');
    }

    // Address
    if (profile.address != null) {
      buffer.writeln('ADR:;;${profile.address};;;;');
    }

    buffer.writeln('END:VCARD');

    return buffer.toString();
  }

  /// Generate a simple contact URL (alternative to vCard)
  static String generateContactUrl(dynamic profile) {
    return 'CONTACT:${profile.fullName}:${profile.email ?? ''}:${profile.phoneNumber ?? ''}';
  }
}
