

import '../models/member.dart';
import '../services/database_helper.dart';
import 'i_mess_repository.dart';

class MemberRepository implements IMemberRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  Future<int> insertMember(Member member) {
    return _dbHelper.insertMember(member);
  }

  @override
  Future<List<Member>> getMembers() {
    return _dbHelper.getMembers();
  }

  @override
  Future<int> updateMember(Member member) {
    return _dbHelper.updateMember(member);
  }

  @override
  Future<int> deleteMember(int id) {
    return _dbHelper.deleteMember(id);
  }
}
