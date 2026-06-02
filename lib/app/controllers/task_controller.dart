import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../models/task_model.dart';
import '../services/firestore_service.dart';
import '../utils/app_notifier.dart';
import 'auth_controller.dart';

class TaskController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthController _authController = Get.find<AuthController>();

  final RxList<TaskModel> tasks = <TaskModel>[].obs;
  final RxList<TaskModel> filteredTasks = <TaskModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  // filterStatus supports: 'all', 'assigned', 'missing', 'done'
  final RxString filterStatus = 'all'.obs;

  // filterCategory supports: 'all', or one of TaskModel.category values
  final RxString filterCategory = 'all'.obs;

  @override
  void onReady() {
    super.onReady();
    applyFilter();
  }

  bool _isDone(TaskModel task) => task.status == 'done';

  bool _isMissing(TaskModel task) =>
      !_isDone(task) && task.deadline.isBefore(DateTime.now());

  String _deriveStatusFrom(TaskModel task) {
    if (_isDone(task)) return 'done';
    if (_isMissing(task)) return 'missing';
    return 'assigned';
  }

  void _normalizeStatuses() {
    for (final t in tasks) {
      final derived = _deriveStatusFrom(t);
      if (t.status != derived) {
        t.status = derived;
      }
    }
  }

  @override
  void onInit() {
    super.onInit();
    ever(_authController.user, (User? user) {
      if (user != null) {
        fetchTasks();
      } else {
        tasks.clear();
        filteredTasks.clear();
      }
    });
  }

  void fetchTasks() {
    final userId = _authController.currentUserId;
    if (userId.isEmpty) return;

    _firestoreService.getTasks(userId).listen((taskList) async {
      final migrated = taskList.map((t) {
        if (t.status == 'completed') {
          t.status = 'done';
        } else if (t.status == 'pending') {
          t.status = t.deadline.isBefore(DateTime.now())
              ? 'missing'
              : 'assigned';
        }
        return t;
      }).toList();

      tasks.value = migrated;
      _normalizeStatuses();

      for (final t in tasks) {
        final derived = _deriveStatusFrom(t);
        if (t.status != derived) {
          _firestoreService.updateTask(t.id!, {'status': derived});
        }
      }

      applyFilter();
    });
  }

  void applyFilter() {
    var result = tasks.toList();

    int statusRank(TaskModel t) => t.status == 'done' ? 2 : 0;

    if (filterStatus.value != 'all') {
      result = result.where((t) => t.status == filterStatus.value).toList();
    }

    if (filterCategory.value != 'all') {
      result = result.where((t) => t.category == filterCategory.value).toList();
    }

    if (searchQuery.value.isNotEmpty) {
      result = result
          .where(
            (t) =>
                t.title.toLowerCase().contains(searchQuery.value.toLowerCase()),
          )
          .toList();
    }

    int priorityRank(String p) {
      switch (p) {
        case 'high':
          return 0;
        case 'medium':
          return 1;
        case 'low':
        default:
          return 2;
      }
    }

    result.sort((a, b) {
      final srA = statusRank(a);
      final srB = statusRank(b);
      if (srA != srB) return srA.compareTo(srB);

      final prA = priorityRank(a.priority);
      final prB = priorityRank(b.priority);
      if (prA != prB) return prA.compareTo(prB);

      final dlA = a.deadline.millisecondsSinceEpoch;
      final dlB = b.deadline.millisecondsSinceEpoch;
      if (dlA != dlB) return dlA.compareTo(dlB);

      return b.createdAt.millisecondsSinceEpoch.compareTo(
        a.createdAt.millisecondsSinceEpoch,
      );
    });

    filteredTasks.value = result;
  }

  void setSearch(String query) {
    searchQuery.value = query;
    applyFilter();
  }

  void setFilter(String status) {
    filterStatus.value = status;
    applyFilter();
  }

  void setCategoryFilter(String category) {
    filterCategory.value = category;
    applyFilter();
  }

  // CREATE
  Future<void> addTask(TaskModel task) async {
    isLoading.value = true;
    await _firestoreService.addTask(task);
    isLoading.value = false;
    Get.back();
    AppNotifier.showSuccess('Berhasil', 'Tugas berhasil ditambahkan');
  }

  // UPDATE
  Future<void> updateTask(String id, Map<String, dynamic> data) async {
    isLoading.value = true;
    await _firestoreService.updateTask(id, data);
    isLoading.value = false;
    Get.back();
    AppNotifier.showSuccess('Berhasil', 'Tugas berhasil diupdate');
  }

  // TOGGLE STATUS
  Future<void> toggleStatus(TaskModel task) async {
    final derivedNext = task.status == 'done'
        ? (task.deadline.isBefore(DateTime.now()) ? 'missing' : 'assigned')
        : 'done';

    await _firestoreService.updateTask(task.id!, {'status': derivedNext});
  }

  // DELETE
  Future<void> deleteTask(String id) async {
    await _firestoreService.deleteTask(id);
    AppNotifier.showSuccess('Berhasil', 'Tugas berhasil dihapus');
  }
}
