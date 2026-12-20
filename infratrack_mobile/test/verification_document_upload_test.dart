import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:infatrack/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final originalClientFactory = ApiService.httpClientFactory;

  tearDown(() async {
    ApiService.httpClientFactory = originalClientFactory;
    await ApiService.signOutForExpiredSession();
  });

  test('verification upload sends mirrored selfie bytes as PNG', () async {
    SharedPreferences.setMockInitialValues({});
    final client = _RecordingClient();
    ApiService.httpClientFactory = () => client;
    final directory = await Directory.systemTemp.createTemp(
      'infratrack-verification-upload-',
    );
    final idFront = File('${directory.path}${Platform.pathSeparator}front.jpg');
    final idBack = File('${directory.path}${Platform.pathSeparator}back.jpg');
    final selfieBytes = Uint8List.fromList([
      137,
      80,
      78,
      71,
      13,
      10,
      26,
      10,
      1,
      2,
      3,
      4,
    ]);

    try {
      await idFront.writeAsBytes([1]);
      await idBack.writeAsBytes([2]);
      await ApiService.login('resident@example.test', 'test-password');
      await ApiService.submitVerificationDocuments(
        idFrontImage: XFile(idFront.path),
        idBackImage: XFile(idBack.path),
        selfieImage: XFile.fromData(selfieBytes, mimeType: 'image/png'),
        selfieFilename: 'selfie-mirrored.png',
        documentType: 'national_id',
      );

      final request = client.requests.last;
      final bodyText = latin1.decode(request.body);

      expect(request.path, endsWith('/mobile/verification-documents'));
      expect(
        bodyText,
        contains('name="selfieImage"; filename="selfie-mirrored.png"'),
      );
      expect(bodyText, contains('content-type: image/png'));
      expect(_containsBytes(request.body, selfieBytes), isTrue);
    } finally {
      await directory.delete(recursive: true);
    }
  });
}

bool _containsBytes(List<int> haystack, List<int> needle) {
  for (var start = 0; start <= haystack.length - needle.length; start++) {
    var match = true;
    for (var offset = 0; offset < needle.length; offset++) {
      if (haystack[start + offset] != needle[offset]) {
        match = false;
        break;
      }
    }
    if (match) return true;
  }
  return false;
}

class _RecordingClient extends http.BaseClient {
  final requests = <_CapturedRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final body = await request.finalize().fold<List<int>>(
      [],
      (bytes, chunk) => bytes..addAll(chunk),
    );
    requests.add(_CapturedRequest(request.url.path, body));

    final responseBody = request.url.path.endsWith('/mobile/auth/login')
        ? jsonEncode({
            'token': 'verification-upload-test-token',
            'user': {'id': 42, 'name': 'Test Resident'},
          })
        : jsonEncode({'verification': 'pending'});
    return http.StreamedResponse(
      Stream.value(utf8.encode(responseBody)),
      200,
      headers: {'content-type': 'application/json'},
    );
  }

  @override
  void close() {}
}

class _CapturedRequest {
  const _CapturedRequest(this.path, this.body);

  final String path;
  final List<int> body;
}
