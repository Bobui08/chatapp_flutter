class QRDataModel {
  final String userId;
  final String userName;
  final String? photoURL;
  final int timestamp;

  QRDataModel({
    required this.userId,
    required this.userName,
    this.photoURL,
    required this.timestamp,
  });

  // Convert to JSON string for QR code
  String toQRString() {
    return '$userId|$userName|${photoURL ?? ''}|$timestamp';
  }

  // Parse from QR code string
  static QRDataModel? fromQRString(String qrString) {
    try {
      final parts = qrString.split('|');
      if (parts.length != 4) return null;

      return QRDataModel(
        userId: parts[0],
        userName: parts[1],
        photoURL: parts[2].isEmpty ? null : parts[2],
        timestamp: int.parse(parts[3]),
      );
    } catch (e) {
      print('Error parsing QR string: $e');
      return null;
    }
  }

  // Check if QR is expired (optional: 24 hours validity)
  bool get isExpired {
    final now = DateTime.now().millisecondsSinceEpoch;
    final qrTime = timestamp;
    final diff = now - qrTime;
    // 24 hours = 86400000 milliseconds
    return diff > 86400000;
  }
}

