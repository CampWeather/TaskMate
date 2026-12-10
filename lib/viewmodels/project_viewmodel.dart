import 'package:flutter/foundation.dart';

import '../data/project_repository.dart';
import '../models/project.dart';

/// ViewModel data proyek.
class ProjectViewModel extends ChangeNotifier {
  ProjectViewModel({ProjectRepository? repository})
      : _repo = repository ?? ProjectRepository();

  final ProjectRepository _repo;

  List<Project> _projects = [];
  bool _isLoading = false;

  List<Project> get projects => List.unmodifiable(_projects);
  bool get isLoading => _isLoading;

  Project? findById(int? id) {
    if (id == null) return null;
    for (final p in _projects) {
      if (p.id == id) return p;
    }
    return null;
  }

  bool isNameTaken(String name, {int? exceptId}) {
    final n = name.trim().toLowerCase();
    return _projects.any((p) => p.id != exceptId && p.name.toLowerCase() == n);
  }

  Future<void> loadProjects() async {
    _isLoading = true;
    notifyListeners();
    try {
      _projects = await _repo.getAll();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int> addProject(Project project) async {
    final id = await _repo.insert(project);
    await loadProjects();
    return id;
  }

  Future<void> updateProject(Project project) async {
    await _repo.update(project);
    await loadProjects();
  }

  Future<void> deleteProject(int id) async {
    await _repo.delete(id);
    await loadProjects();
  }
}
