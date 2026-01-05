import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

class ContactsSocket {
  final String wsUrl; // e.g. ws://127.0.0.1:8072/ws
  final Future<String?> Function() getToken;

  WebSocketChannel? _ch;
  StreamSubscription? _sub;

  final _stream = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get stream => _stream.stream;

  ContactsSocket({required this.wsUrl, required this.getToken});

  Future<void> connect() async {
    final token = await getToken();
    final uri = Uri.parse(wsUrl);

    final withToken = uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        if (token != null) "token": token,
      },
    );

    _ch = WebSocketChannel.connect(withToken);

    _sub = _ch!.stream.listen((event) {
      try {
        final m = jsonDecode(event as String) as Map<String, dynamic>;
        _stream.add(m);
      } catch (_) {}
    });
  }

  void send(Map<String, dynamic> data) {
    _ch?.sink.add(jsonEncode(data));
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    await _stream.close();
    await _ch?.sink.close();
  }
}
