import 'package:mongo_dart/mongo_dart.dart';
import 'package:server/Models/ExercicioModel.dart';
import 'package:server/Models/TreinoModel.dart';
import 'package:server/Services/TreinoService.dart';
import 'package:server/data/DAO/TreinoDAO.dart';

class FakeTreinoService extends TreinoService {
  FakeTreinoService() : super(TreinoDAO(Db('mongodb://localhost/test')));

  final ObjectId userId = ObjectId.fromHexString('65f123abc456def789012346');
  String? listedUserId;
  String? deletedTreinoId;
  TreinoModel? updatedTreino;
  String? updatedId;

  @override
  Future<List<TreinoModel>> listTreinos(String userid) async {
    listedUserId = userid;
    return [
      TreinoModel(
        treinoId: ObjectId.fromHexString('65f123abc456def789012345'),
        nome: 'Treino A',
        userId: userId,
        itemTreino: [
          ItemTreino(
            exercicio: ExercicioModel(
              nome: 'Supino',
              musculosAlvo: ['Peito'],
              descricao: 'Empurrar a barra',
              execucao: 'Deitado no banco',
            ),
            repeticoes: 10,
            intervalo: 60,
            serie: 3,
          ),
        ],
      ),
    ];
  }

  @override
  Future<String> deleteTreino(String treinoid) async {
    deletedTreinoId = treinoid;
    return treinoid;
  }

  @override
  Future<ObjectId> findTreinoUserId(String treinoId) async => userId;

  @override
  Future<Set<ExercicioModel>> verifyExercicios(
    List<String> listaNomesExercicios,
  ) async {
    return {
      ExercicioModel(
        nome: 'Supino',
        musculosAlvo: ['Peito'],
        descricao: 'Empurrar a barra',
        execucao: 'Deitado no banco',
      ),
    };
  }

  @override
  Future<void> updateTreino(String treinoId, TreinoModel treino) async {
    updatedId = treinoId;
    updatedTreino = treino;
  }
}
