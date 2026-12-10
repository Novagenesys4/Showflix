import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showflix/core/api_config.dart';
import 'package:showflix/services/tmdb_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MockClient jsonClient(
    void Function(Uri uri, Map<String, String> headers) onRequest,
  ) {
    return MockClient((request) async {
      onRequest(request.url, request.headers);
      return http.Response(
        jsonEncode({'results': <Object>[]}),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
  }

  test('la clé de compilation est prioritaire sur la clé locale', () async {
    SharedPreferences.setMockInitialValues({
      ApiConfig.tmdbKeyPreference: 'local-key',
    });
    final preferences = await SharedPreferences.getInstance();
    Uri? requested;

    final service = TmdbService(
      preferences,
      compiledApiKey: 'compiled-key',
      client: jsonClient((uri, _) => requested = uri),
    );

    expect(service.hasCompiledCredentials, isTrue);
    expect(service.isUsingCompiledKey, isTrue);
    expect(service.isUsingManualKey, isFalse);

    await service.search('matrix');
    expect(requested, isNotNull);
    expect(requested!.queryParameters['api_key'], 'compiled-key');
    expect(requested!.queryParameters['language'], 'fr-FR');

    // Même une clé locale enregistrée après le lancement est ignorée.
    await service.saveManualKey('another-local-key');
    await service.search('matrix');
    expect(requested!.queryParameters['api_key'], 'compiled-key');
  });

  test('sans clé de compilation, la clé locale reste utilisée', () async {
    SharedPreferences.setMockInitialValues({
      ApiConfig.tmdbKeyPreference: 'local-key',
    });
    final preferences = await SharedPreferences.getInstance();
    Uri? requested;

    final service = TmdbService(
      preferences,
      client: jsonClient((uri, _) => requested = uri),
    );

    expect(service.hasCompiledCredentials, isFalse);
    expect(service.isUsingCompiledKey, isFalse);
    expect(service.isUsingManualKey, isTrue);

    await service.search('matrix');
    expect(requested!.queryParameters['api_key'], 'local-key');
  });

  test('un jeton de lecture compilé prime et remplace api_key', () async {
    SharedPreferences.setMockInitialValues({
      ApiConfig.tmdbKeyPreference: 'local-key',
    });
    final preferences = await SharedPreferences.getInstance();
    Uri? requested;
    Map<String, String>? sentHeaders;

    final service = TmdbService(
      preferences,
      compiledReadToken: 'compiled-read-token',
      client: jsonClient((uri, headers) {
        requested = uri;
        sentHeaders = headers;
      }),
    );

    expect(service.hasCredentials, isTrue);
    expect(service.isUsingCompiledKey, isTrue);
    expect(service.isUsingManualKey, isFalse);

    await service.search('matrix');
    expect(requested!.queryParameters.containsKey('api_key'), isFalse);
    expect(sentHeaders!['Authorization'], 'Bearer compiled-read-token');
  });

  test('aucun identifiant configuré signale une clé manquante', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    final service = TmdbService(preferences, client: jsonClient((_, _) {}));

    expect(service.hasCredentials, isFalse);
    expect(
      () => service.search('matrix'),
      throwsA(
        isA<TmdbException>().having(
          (error) => error.missingKey,
          'missingKey',
          isTrue,
        ),
      ),
    );
  });
}
