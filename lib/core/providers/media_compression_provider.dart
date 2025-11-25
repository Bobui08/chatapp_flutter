import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chatapp_flutter/core/services/media_compression_service.dart';

final mediaCompressionServiceProvider = Provider<MediaCompressionService>((
  ref,
) {
  return MediaCompressionService();
});
