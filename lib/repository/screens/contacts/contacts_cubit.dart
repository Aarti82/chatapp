import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'contacts_api.dart';
import 'contacts_socket.dart';
import 'contacts_state.dart';

class ContactsCubit extends Cubit<ContactsState> {
  final ContactsApi api;
  final ContactsSocket socket;

  Timer? _debounce;
  StreamSubscription? _wsSub;

  ContactsCubit({required this.api, required this.socket})
    : super(ContactsState.initial()) {
    _initWs();
    loadInitial();
  }

  Future<void> loadInitial() async {
    // empty query loads default contacts list from backend if you support it
    await search("");
  }

  Future<void> _initWs() async {
    await socket.connect();

    // Subscribe online status events from backend
    // Expect: { "type":"presence", "user_id":"123", "online":true }
    _wsSub = socket.stream.listen((m) {
      if (m["type"] == "presence") {
        final uid = m["user_id"]?.toString();
        final online = m["online"] == true;

        if (uid == null) return;

        final updated = state.contacts.map((c) {
          if (c.userId == uid) return c.copyWith(isOnline: online);
          return c;
        }).toList();

        emit(state.copyWith(contacts: updated));
      }

      // unread example: { "type":"unread", "user_id":"123", "count":2 }
      if (m["type"] == "unread") {
        final uid = m["user_id"]?.toString();
        final count = (m["count"] is int) ? m["count"] as int : 0;
        if (uid == null) return;

        final updated = state.contacts.map((c) {
          if (c.userId == uid) return c.copyWith(unreadCount: count);
          return c;
        }).toList();

        emit(state.copyWith(contacts: updated));
      }
    });
  }

  void onQueryChanged(String q) {
    emit(state.copyWith(query: q));

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      search(q);
    });
  }

  Future<void> search(String q) async {
    emit(state.copyWith(loading: true));
    final results = await api.searchContacts(q);
    emit(state.copyWith(contacts: results, loading: false));
  }

  @override
  Future<void> close() async {
    _debounce?.cancel();
    await _wsSub?.cancel();
    await socket.dispose();
    return super.close();
  }
}
