import 'dart:convert';
import 'package:http/http.dart' as http;
import '../secret/videosdk_config.dart';

class VideoSDKService {
  static Future<String> getToken() async {
    if (VideoSDKConfig.token.isEmpty) {
      throw Exception('VideoSDK token not configured');
    }
    return VideoSDKConfig.token;
  }

  static Future<String> createMeeting() async {
    try {
      final token = await getToken();
      final response = await http.post(
        Uri.parse('${VideoSDKConfig.baseUrl}/v2/rooms'),
        headers: {
          'Authorization': token,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data['roomId'];
      } else {
        throw Exception(
          'Failed to create meeting: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Error creating meeting: $e');
    }
  }

  static Future<bool> validateMeeting(String meetingId) async {
    try {
      final token = await getToken();
      final response = await http.get(
        Uri.parse('${VideoSDKConfig.baseUrl}/v2/rooms/$meetingId'),
        headers: {'Authorization': token},
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
