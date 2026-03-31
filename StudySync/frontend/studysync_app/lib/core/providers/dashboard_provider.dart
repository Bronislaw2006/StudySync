import 'package:flutter/material.dart';

import '../../../models/groups_model.dart';
import '../../../services/groups_repository.dart';
import '../auth/auth_controller.dart';
import '../../features/dashboard/dashboard_data_service.dart';

class DashboardProvider extends ChangeNotifier {
  List<GroupAnnouncementItem> _announcements = [];
  bool _loadingAnnouncements = true;
  DashboardStats? _stats;
  bool _loadingStats = true;

  List<GroupAnnouncementItem> get announcements => _announcements;
  bool get loadingAnnouncements => _loadingAnnouncements;
  DashboardStats? get stats => _stats;
  bool get loadingStats => _loadingStats;

  Future<void> loadData({
    required bool isLoggedIn,
    required String? username,
    required UserRole? role,
  }) async {
    if (!isLoggedIn || username == null || role == null) {
      _announcements = [];
      _loadingAnnouncements = false;
      _stats = null;
      _loadingStats = false;
      notifyListeners();
      return;
    }

    _loadingAnnouncements = true;
    _loadingStats = true;
    notifyListeners();

    final results = await Future.wait([
      GroupsRepository.getAnnouncementsForUser(username, role),
      DashboardDataService.loadStats(username, role),
    ]);

    _announcements = results[0] as List<GroupAnnouncementItem>;
    _stats = results[1] as DashboardStats?;
    _loadingAnnouncements = false;
    _loadingStats = false;
    notifyListeners();
  }
}
