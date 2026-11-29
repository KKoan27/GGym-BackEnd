import 'dart:convert';

import 'package:server/Controllers/TreinosController.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import 'fakeTreinoService.dart';

void main() {
  group('PUT /treino', () {
    const treinoId = '65f123abc456def789012345';

    test('atualiza o treino com os exercícios informados', () async {
      final service = FakeTreinoService();
      final controller = Treinoscontroller(service);

      final response = await controller.updateTreino(
        Request(
          'PUT',
          Uri.parse('http://localhost/treino?TreinoId=$treinoId'),
          body: jsonEncode({
            'nomeTreino': 'Treino A',
            'exercicios': [
              {'nome': 'Supino', 'repeticoes': 10, 'intervalo': 60, 'serie': 3},
            ],
          }),
        ),
      );

      expect(response.statusCode, 200);
      expect(await response.readAsString(), contains('Treino A'));
      expect(service.updatedId, treinoId);
      expect(service.updatedTreino?.treinoId.oid, treinoId);
      expect(service.updatedTreino?.nome, 'Treino A');
      expect(service.updatedTreino?.userId, service.userId);
      expect(service.updatedTreino?.itemTreino, hasLength(1));
      expect(service.updatedTreino?.itemTreino.single.exercicio.nome, 'Supino');
      expect(service.updatedTreino?.itemTreino.single.repeticoes, 10);
      expect(service.updatedTreino?.itemTreino.single.intervalo, 60);
      expect(service.updatedTreino?.itemTreino.single.serie, 3);
    });

    test('retorna 400 quando o identificador do treino está ausente', () async {
      final service = FakeTreinoService();
      final controller = Treinoscontroller(service);

      final response = await controller.updateTreino(
        Request(
          'PUT',
          Uri.parse('http://localhost/treino'),
          body: jsonEncode({'nomeTreino': 'Treino A', 'exercicios': []}),
        ),
      );

      expect(response.statusCode, 400);
      expect(service.updatedTreino, isNull);
    });
  });

  group('GET /treino', () {
    test('busca os treinos do usuário informado', () async {
      final service = FakeTreinoService();
      final controller = Treinoscontroller(service);

      final response = await controller.listTreinos(
        Request(
          'GET',
          Uri.parse('http://localhost/treino?userid=${service.userId.oid}'),
        ),
      );

      expect(response.statusCode, 200);
      final treinos =
          jsonDecode(await response.readAsString()) as List<dynamic>;
      expect(treinos, hasLength(1));
      expect(treinos.single['nomeTreino'], 'Treino A');
      expect(treinos.single['exercicios'].single['nome'], 'Supino');
      expect(service.listedUserId, service.userId.oid);
    });

    test(
      'retorna 400 quando o identificador do usuário está ausente',
      () async {
        final service = FakeTreinoService();
        final controller = Treinoscontroller(service);

        final response = await controller.listTreinos(
          Request('GET', Uri.parse('http://localhost/treino')),
        );

        expect(response.statusCode, 400);
        expect(service.listedUserId, isNull);
      },
    );
  });

  group('DELETE /treino', () {
    const treinoId = '65f123abc456def789012345';

    test('deleta o treino informado', () async {
      final service = FakeTreinoService();
      final controller = Treinoscontroller(service);

      final response = await controller.deleteTreino(
        Request(
          'DELETE',
          Uri.parse('http://localhost/treino?treinoId=$treinoId'),
        ),
      );

      expect(response.statusCode, 200);
      final body =
          jsonDecode(await response.readAsString()) as Map<String, dynamic>;
      expect(body['message'], 'Deleção executada com sucesso');
      expect(body['id'], treinoId);
      expect(service.deletedTreinoId, treinoId);
    });

    test('retorna 400 quando o identificador do treino está ausente', () async {
      final service = FakeTreinoService();
      final controller = Treinoscontroller(service);

      final response = await controller.deleteTreino(
        Request('DELETE', Uri.parse('http://localhost/treino')),
      );

      expect(response.statusCode, 400);
      expect(service.deletedTreinoId, isNull);
    });
  });
}
