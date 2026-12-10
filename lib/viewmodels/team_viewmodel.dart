import 'package:flutter/foundation.dart';

import '../data/team_repository.dart';
import '../models/division.dart';
import '../models/member.dart';

/// ViewModel tim: divisi dan anggota.
class TeamViewModel extends ChangeNotifier {
  TeamViewModel({TeamRepository? repository})
      : _repo = repository ?? TeamRepository();

  final TeamRepository _repo;

  List<Division> _divisions = [];
  List<Member> _members = [];
  bool _isLoading = false;

  List<Division> get divisions => List.unmodifiable(_divisions);
  List<Member> get members => List.unmodifiable(_members);
  bool get isLoading => _isLoading;

  Division? findDivision(int? id) {
    if (id == null) return null;
    for (final d in _divisions) {
      if (d.id == id) return d;
    }
    return null;
  }

  Member? findMember(int? id) {
    if (id == null) return null;
    for (final m in _members) {
      if (m.id == id) return m;
    }
    return null;
  }

  List<Member> membersOfDivision(int? divisionId) => divisionId == null
      ? members
      : _members.where((m) => m.divisionId == divisionId).toList();

  bool isDivisionNameTaken(String name, {int? exceptId}) {
    final n = name.trim().toLowerCase();
    return _divisions.any((d) => d.id != exceptId && d.name.toLowerCase() == n);
  }

  bool isMemberNameTaken(String name, {int? exceptId}) {
    final n = name.trim().toLowerCase();
    return _members.any((m) => m.id != exceptId && m.name.toLowerCase() == n);
  }

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();
    try {
      _divisions = await _repo.getDivisions();
      _members = await _repo.getMembers();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------- Divisi ----------
  Future<int> addDivision(Division division) async {
    final id = await _repo.insertDivision(division);
    await loadAll();
    return id;
  }

  Future<void> updateDivision(Division division) async {
    await _repo.updateDivision(division);
    await loadAll();
  }

  Future<void> deleteDivision(int id) async {
    await _repo.deleteDivision(id);
    await loadAll();
  }

  // ---------- Anggota ----------
  Future<int> addMember(Member member) async {
    final id = await _repo.insertMember(member);
    await loadAll();
    return id;
  }

  Future<void> updateMember(Member member) async {
    await _repo.updateMember(member);
    await loadAll();
  }

  Future<void> deleteMember(int id) async {
    await _repo.deleteMember(id);
    await loadAll();
  }
}
