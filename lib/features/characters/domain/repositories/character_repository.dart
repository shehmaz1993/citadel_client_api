import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/entities.dart';


abstract class CharacterRepository {

  Future<Either<Failure, List<Character>>> getCharacters({required int page});


  Future<Either<Failure, Unit>> updateCharacter(Character character);


  Future<Either<Failure, Unit>> toggleFavorite(int id);

  Future<Either<Failure, Unit>> resetCharacter(int id);

  Stream<List<Character>> watchCharacters();

  Stream<List<Character>> watchFilteredCharacters({
    String query = '',
    String? status,
  });

}