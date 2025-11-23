import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;

class SupabaseService {
  static SupabaseClient? _client;

  static SupabaseClient get client {
    if (_client == null) {
      throw Exception('Supabase not initialized. Call initialize() first.');
    }
    return _client!;
  }

  static Future<void> initialize() async {
    await dotenv.load(fileName: ".env");

    final supabaseUrl = dotenv.env['SUPABASE_URL'];
    final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];

    if (supabaseUrl == null || supabaseAnonKey == null) {
      throw Exception('Supabase URL or ANON KEY not found in .env file');
    }

    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);

    _client = Supabase.instance.client;
  }

  // Upload file to Supabase Storage with authenticated user
  static Future<String?> uploadFile({
    required String bucket,
    required String path,
    required File file,
  }) async {
    try {
      final supabaseUrl = dotenv.env['SUPABASE_URL'];
      final supabaseKey = dotenv.env['SUPABASE_ANON_KEY'];

      if (supabaseUrl == null || supabaseKey == null) {
        throw Exception('Supabase credentials not found');
      }

      final fileBytes = await file.readAsBytes();
      final url = '$supabaseUrl/storage/v1/object/$bucket/$path';

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $supabaseKey',
          'Content-Type': 'image/jpeg',
          'x-upsert': 'true',
        },
        body: fileBytes,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Get public URL
        final publicUrl = '$supabaseUrl/storage/v1/object/public/$bucket/$path';
        print('Upload successful. Public URL: $publicUrl');
        return publicUrl;
      } else {
        print(
          'Upload failed. Status: ${response.statusCode}, Body: ${response.body}',
        );
        return null;
      }
    } catch (e) {
      print('Error uploading file to Supabase: $e');
      return null;
    }
  }

  // Upload file using Supabase SDK (recommended approach)
  static Future<String?> uploadFileWithSDK({
    required String bucket,
    required String path,
    required File file,
  }) async {
    try {
      final fileBytes = await file.readAsBytes();

      // Upload using Supabase client
      await client.storage
          .from(bucket)
          .uploadBinary(
            path,
            fileBytes,
            fileOptions: const FileOptions(upsert: true),
          );

      // Get public URL
      final publicUrl = client.storage.from(bucket).getPublicUrl(path);
      print('Upload successful. Public URL: $publicUrl');
      return publicUrl;
    } catch (e) {
      print('Error uploading file with SDK: $e');
      return null;
    }
  }

  // Delete file from Supabase Storage
  static Future<bool> deleteFile({
    required String bucket,
    required String path,
  }) async {
    try {
      await client.storage.from(bucket).remove([path]);
      return true;
    } catch (e) {
      print('Error deleting file from Supabase: $e');
      return false;
    }
  }
}
