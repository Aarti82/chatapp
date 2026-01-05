import 'dart:convert';
import 'package:http/http.dart' as http;
import 'contact_model.dart';

class ContactsApi {
  final String baseUrl; // e.g. http://127.0.0.1:8072
  final Future<String?> Function() getToken;

  ContactsApi({required this.baseUrl, required this.getToken});

  Future<List<ContactModel>> searchContacts(String query) async {
    final token = await getToken();
    final uri = Uri.parse(
      "$baseUrl/contacts/search?q=${Uri.encodeQueryComponent(query)}",
    );

    final res = await http.get(
      uri,
      headers: {
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      },
    );

    if (res.statusCode != 200) return [];

    final body = jsonDecode(res.body);
    final list = (body is List) ? body : (body["data"] ?? []);
    return (list as List)
        .map((e) => ContactModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
