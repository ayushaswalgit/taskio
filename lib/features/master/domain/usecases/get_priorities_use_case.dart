import '../entities/priority_entity.dart';
import '../repositories/master_repository.dart';

class GetPrioritiesUseCase {
  const GetPrioritiesUseCase(this._repository);

  final MasterRepository _repository;

  Future<List<PriorityEntity>> call() {
    return _repository.getPriorities();
  }
}