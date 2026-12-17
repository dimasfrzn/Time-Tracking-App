import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';

class TimeEntryProvider with ChangeNotifier {
  final Box _box = Hive.box('time_tracker_box');

  List<Project> _projects = [];
  List<Task> _tasks = [];
  List<TimeEntry> _entries = [];

  List<Project> get projects => _projects;
  List<Task> get tasks => _tasks;
  List<TimeEntry> get entries => _entries;

  TimeEntryProvider() {
    _loadData();
  }

  void _loadData() {
    // Load Projects
    final projectsData = _box.get('projects');
    if (projectsData != null) {
      final List decoded = jsonDecode(projectsData);
      _projects = decoded.map((e) => Project.fromJson(e)).toList();
    } else {
      // Data default awal sesuai contoh di PDF
      _projects = [
        Project(id: '1', name: 'Project Alpha'),
        Project(id: '2', name: 'Project Beta'),
        Project(id: '3', name: 'Project Gamma'),
      ];
      _saveProjects();
    }

    // Load Tasks
    final tasksData = _box.get('tasks');
    if (tasksData != null) {
      final List decoded = jsonDecode(tasksData);
      _tasks = decoded.map((e) => Task.fromJson(e)).toList();
    } else {
      _tasks = [
        Task(id: '1', name: 'Task A'),
        Task(id: '2', name: 'Task B'),
        Task(id: '3', name: 'Task C'),
      ];
      _saveTasks();
    }

    // Load Time Entries
    final entriesData = _box.get('timeEntries');
    if (entriesData != null) {
      final List decoded = jsonDecode(entriesData);
      _entries = decoded.map((e) => TimeEntry.fromJson(e)).toList();
    }

    notifyListeners();
  }

  void _saveProjects() {
    _box.put('projects', jsonEncode(_projects.map((e) => e.toJson()).toList()));
  }

  void _saveTasks() {
    _box.put('tasks', jsonEncode(_tasks.map((e) => e.toJson()).toList()));
  }

  void _saveEntries() {
    _box.put('timeEntries', jsonEncode(_entries.map((e) => e.toJson()).toList()));
  }

  // CRUD Time Entries
  void addTimeEntry(TimeEntry entry) {
    _entries.add(entry);
    _saveEntries();
    notifyListeners();
  }

  void deleteTimeEntry(String id) {
    _entries.removeWhere((entry) => entry.id == id);
    _saveEntries();
    notifyListeners();
  }

  // CRUD Projects
  void addProject(Project project) {
    _projects.add(project);
    _saveProjects();
    notifyListeners();
  }

  void deleteProject(String id) {
    _projects.removeWhere((p) => p.id == id);
    _saveProjects();
    notifyListeners();
  }

  // CRUD Tasks
  void addTask(Task task) {
    _tasks.add(task);
    _saveTasks();
    notifyListeners();
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _saveTasks();
    notifyListeners();
  }

  String getProjectNameById(String id) {
    return _projects
        .firstWhere((p) => p.id == id, orElse: () => Project(id: '', name: 'Unknown Project'))
        .name;
  }

  String getTaskNameById(String id) {
    return _tasks
        .firstWhere((t) => t.id == id, orElse: () => Task(id: '', name: 'Unknown Task'))
        .name;
  }
}