import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/llm/sse_client.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class ChatApi {
  const ChatApi(this._dio);

  final Dio _dio;

  Future<Stream<SseEvent>> streamChat({
    required String message,
    String? sessionId,
  }) async {
    final extra = sessionId == null ? null : {'session_id': sessionId};

    final response = await _dio.post<ResponseBody>(
      ApiEndpoints.chatStream,
      data: {
        'message': message,
        ...?extra,
      },
      options: Options(
        responseType: ResponseType.stream,
        headers: const {'Accept': 'text/event-stream'},
      ),
    );

    final body = response.data;
    if (body == null) {
      throw StateError('Empty stream response');
    }
    return parseSse(body.stream);
  }
}

final chatApiProvider = Provider<ChatApi>((ref) {
  return ChatApi(ref.watch(dioProvider));
});
