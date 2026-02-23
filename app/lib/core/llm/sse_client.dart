import 'dart:convert';

class SseEvent {
  const SseEvent({required this.event, required this.data});

  final String event;
  final String data;
}

Stream<SseEvent> parseSse(Stream<List<int>> source) async* {
  var currentEvent = 'message';
  final dataBuffer = StringBuffer();

  await for (final line
      in source.transform(utf8.decoder).transform(const LineSplitter())) {
    if (line.isEmpty) {
      if (dataBuffer.isNotEmpty) {
        yield SseEvent(event: currentEvent, data: dataBuffer.toString());
        dataBuffer.clear();
        currentEvent = 'message';
      }
      continue;
    }

    if (line.startsWith('event:')) {
      currentEvent = line.substring(6).trim();
      continue;
    }

    if (line.startsWith('data:')) {
      if (dataBuffer.isNotEmpty) {
        dataBuffer.write('\n');
      }
      dataBuffer.write(line.substring(5).trimRight());
    }
  }
}
