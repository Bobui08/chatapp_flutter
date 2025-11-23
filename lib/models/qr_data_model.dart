import 'package:freezed_annotation/freezed_annotation.dart';

part 'qr_data_model.freezed.dart';
part 'qr_data_model.g.dart';

@freezed
sealed class QRDataModel with _$QRDataModel {
  const QRDataModel._();

  const factory QRDataModel({
    required String userId,
    required String userName,
    String? photoURL,
    required int timestamp,
  }) = _QRDataModel;

  factory QRDataModel.fromJson(Map<String, dynamic> json) =>
      _$QRDataModelFromJson(json);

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
