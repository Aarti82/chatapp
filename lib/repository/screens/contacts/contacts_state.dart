import 'contact_model.dart';

class ContactsState {
  final List<ContactModel> contacts;
  final bool loading;
  final String query;

  const ContactsState({
    required this.contacts,
    required this.loading,
    required this.query,
  });

  factory ContactsState.initial() =>
      const ContactsState(contacts: [], loading: false, query: "");

  ContactsState copyWith({
    List<ContactModel>? contacts,
    bool? loading,
    String? query,
  }) {
    return ContactsState(
      contacts: contacts ?? this.contacts,
      loading: loading ?? this.loading,
      query: query ?? this.query,
    );
  }
}
