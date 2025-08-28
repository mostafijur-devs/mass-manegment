
import '../models/contribution.dart';
import '../services/database_helper.dart';
import 'i_mess_repository.dart';

class ContributionRepository implements IContributionRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  Future<int> insertContribution(Contribution contribution) {
    return _dbHelper.insertContribution(contribution);
  }

  @override
  Future<List<Contribution>> getContributions() {
    return _dbHelper.getContributions();
  }

  @override
  Future<int> updateContribution(Contribution contribution) {
    return _dbHelper.updateContribution(contribution);
  }

  @override
  Future<int> deleteContribution(int id) {
    return _dbHelper.deleteContribution(id);
  }
}
