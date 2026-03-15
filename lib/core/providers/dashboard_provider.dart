import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/groups_repository.dart';
import '../../../models/groups_model.dart';
import '../../../core/auth/auth_controller.dart';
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

  Future<void> loadData(BuildContext context) async {
    final auth = Provider.of<AuthController>(context, listen: false);

    if (!auth.isLoggedIn) {
      _announcements = [];
      _loadingAnnouncements = false;
      _stats = null;
      _loadingStats = false;
      notifyListeners();
      return;
    }

    // Load announcements
    _loadingAnnouncements = true;
    notifyListeners();
    final items = await GroupsRepository.getAnnouncementsForUser(
      auth.username ?? '',
      auth.role,
    );
    _announcements = items;
    _loadingAnnouncements = false;

    // Load stats  
    _loadingStats = true;
    notifyListeners();
    final statsData = await DashboardDataService.loadStats(
      auth.username,
      auth.role,
    );
    _stats = statsData;
    _loadingStats = false;

    notifyListeners();
  }
}

