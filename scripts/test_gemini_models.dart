import 'dart:convert';
import 'dart:io';

void main() async {
  const apiKey = 'AIzaSyCcfjY4_r3MpHLPEn3pu-1RbPc_6x9x4Jw';

  print('🔍 Verificando modelos disponibles en Google AI...\n');

  // Lista de URLs para probar
  final urls = [
    'https://generativelanguage.googleapis.com/v1beta/models?key=$apiKey',
    'https://generativelanguage.googleapis.com/v1/models?key=$apiKey',
  ];

  final client = HttpClient();

  for (int i = 0; i < urls.length; i++) {
    final url = urls[i];
    print('📡 Probando API v${i == 0 ? 'beta' : '1'}: ${url.split('?')[0]}');

    try {
      final uri = Uri.parse(url);
      final request = await client.getUrl(uri);
      final response = await request.close();

      if (response.statusCode == 200) {
        final responseBody = await response.transform(utf8.decoder).join();
        final data = jsonDecode(responseBody);

        print('✅ Conexión exitosa!');
        print('📋 Modelos disponibles:');

        if (data['models'] != null) {
          for (var model in data['models']) {
            final name = model['name'] ?? 'Sin nombre';
            final displayName = model['displayName'] ?? 'Sin descripción';
            final supportedMethods = model['supportedGenerationMethods'] ?? [];

            print('  🤖 $name');
            print('     Nombre: $displayName');
            print('     Métodos: ${supportedMethods.join(', ')}');
            print('');
          }
        } else {
          print('❌ No se encontraron modelos en la respuesta');
        }
      } else {
        print('❌ Error HTTP ${response.statusCode}');
        final errorBody = await response.transform(utf8.decoder).join();
        print('   Detalle: $errorBody');
      }
    } catch (e) {
      print('❌ Error de conexión: $e');
    }

    print('\n' + '=' * 50 + '\n');
  }

  // Probar modelos específicos
  print('🧪 Probando modelos específicos...\n');

  final testModels = [
    'gemini-2.5-flash',
    'gemini-flash-latest',
    'gemini-2.0-flash',
    'gemini-2.5-pro',
  ];

  for (final model in testModels) {
    print('🔬 Probando modelo: $model');
    final testUrl =
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey';

    try {
      final uri = Uri.parse(testUrl);
      final request = await client.postUrl(uri);
      request.headers.set('Content-Type', 'application/json');

      final body = jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': 'Hola, di solo "Funciono correctamente"'}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.1,
          'maxOutputTokens': 50,
        }
      });

      request.write(body);
      final response = await request.close();

      if (response.statusCode == 200) {
        final responseBody = await response.transform(utf8.decoder).join();
        final data = jsonDecode(responseBody);

        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          final text = data['candidates'][0]['content']['parts'][0]['text'];
          print('   ✅ Respuesta: $text');
        } else {
          print('   ❌ Sin respuesta válida');
        }
      } else {
        print('   ❌ Error ${response.statusCode}');
        final errorBody = await response.transform(utf8.decoder).join();
        print('   Detalle: $errorBody');
      }
    } catch (e) {
      print('   ❌ Error: $e');
    }

    print('');
  }

  client.close();
  print('🏁 Diagnóstico completado!');
}
