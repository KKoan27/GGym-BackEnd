import 'dart:convert';
import "lib/fakeUserService.dart";
import 'package:server/Controllers/UserController.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  group('PUT /user', () {
    test('atualiza as configurações do usuário', () async {
      final service = FakeUserService();
      final controller = UserController(service);

      final response = await controller.updateSettings(
        Request(
          'PUT',
          Uri.parse('http://localhost/user'),
          body: jsonEncode({
            'email': 'aluno@example.com',
            'altura': 1.75,
            'peso': 72,
          }),
        ),
      );

      expect(response.statusCode, 200);
      expect(await response.readAsString(), 'Configurações executadas');
      expect(service.settings?.email, 'aluno@example.com');
      expect(service.settings?.altura, 1.75);
      expect(service.settings?.peso, 72.0);
    });

    test('retorna 400 quando faltam parâmetros obrigatórios', () async {
      final service = FakeUserService();
      final controller = UserController(service);

      final response = await controller.updateSettings(
        Request(
          'PUT',
          Uri.parse('http://localhost/user'),
          body: jsonEncode({'email': 'aluno@example.com'}),
        ),
      );

      expect(response.statusCode, 400);
      expect(service.settings, isNull);
    });
  });
}
