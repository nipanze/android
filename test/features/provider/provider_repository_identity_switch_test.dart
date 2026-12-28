import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nipanze/features/provider/data/repositories/provider_repository.dart';
import 'package:nipanze/features/provider/domain/entities/provider_category_type.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('identity switch sends an explicit empty setup draft when absent',
      () async {
    Map<String, dynamic>? requestBody;
    final client = SupabaseClient(
      'https://example.supabase.co',
      'test-anon-key',
      httpClient: MockClient((request) async {
        requestBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          '{}',
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    addTearDown(client.dispose);

    final repository = ProviderRepository(client);
    await repository.switchProviderIdentity(
      categorySlug: 'loans',
      type: ProviderCategoryType.individual,
      presentation: const {'display_name': 'Test Provider'},
    );

    expect(requestBody, {
      'p_category_slug': 'loans',
      'p_to_identity': 'individual',
      'p_presentation': {'display_name': 'Test Provider'},
      'p_confirm': true,
      'p_setup_draft': <String, dynamic>{},
    });
  });
}
