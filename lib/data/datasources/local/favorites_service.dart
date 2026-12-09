import 'package:hive_flutter/hive_flutter.dart';

class FavoritesService {
  static const String boxName = 'favorites';
  static const String _onboardingKey = 'has_completed_club_selection_flow_v2';
  
  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(boxName);
  }

  Box get _box => Hive.box(boxName);

  List<int> getFavoriteTeams() {
    return _box.get('teams', defaultValue: <int>[])!.cast<int>();
  }

  Future<void> saveFavoriteTeams(List<int> teams) async {
    await _box.put('teams', teams);
  }

  Future<void> toggleFavoriteTeam(int teamId) async {
    final teams = getFavoriteTeams();
    if (teams.contains(teamId)) {
      teams.remove(teamId);
    } else {
      teams.add(teamId);
    }
    await saveFavoriteTeams(teams);
  }

  bool isFavoriteTeam(int teamId) {
    final teams = getFavoriteTeams();
    return teams.contains(teamId);
  }

  Future<void> addFavoriteTeams(List<int> newTeams) async {
    final teams = getFavoriteTeams();
    for (final id in newTeams) {
      if (!teams.contains(id)) {
        teams.add(id);
      }
    }
    await saveFavoriteTeams(teams);
  }

  bool hasCompletedOnboarding() {
    return _box.get(_onboardingKey, defaultValue: false) as bool;
  }

  Future<void> setCompletedOnboarding([bool completed = true]) async {
    await _box.put(_onboardingKey, completed);
  }

  Future<void> resetOnboarding() async {
    await _box.put(_onboardingKey, false);
    await _box.delete('teams');
  }

  bool areNotificationsEnabled() {
    return _box.get('notifications_enabled', defaultValue: true) as bool;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _box.put('notifications_enabled', enabled);
  }

  bool areLineupAlertsEnabled() {
    return _box.get('notif_lineups_enabled', defaultValue: true) as bool;
  }

  Future<void> setLineupAlertsEnabled(bool enabled) async {
    await _box.put('notif_lineups_enabled', enabled);
  }

  bool areKickoffAlertsEnabled() {
    return _box.get('notif_kickoff_enabled', defaultValue: true) as bool;
  }

  Future<void> setKickoffAlertsEnabled(bool enabled) async {
    await _box.put('notif_kickoff_enabled', enabled);
  }

  bool areGoalAlertsEnabled() {
    return _box.get('notif_goals_enabled', defaultValue: true) as bool;
  }

  Future<void> setGoalAlertsEnabled(bool enabled) async {
    await _box.put('notif_goals_enabled', enabled);
  }

  bool areAiDigestAlertsEnabled() {
    return _box.get('notif_ai_digest_enabled', defaultValue: true) as bool;
  }

  Future<void> setAiDigestAlertsEnabled(bool enabled) async {
    await _box.put('notif_ai_digest_enabled', enabled);
  }

  List<String> getNotifiedKeys() {
    final raw = _box.get('notified_event_keys', defaultValue: <String>[]);
    return List<String>.from(raw as List);
  }

  Future<void> markKeyNotified(String key) async {
    final list = getNotifiedKeys();
    if (!list.contains(key)) {
      list.add(key);
      // Keep bounded to last 200 keys
      if (list.length > 200) {
        list.removeRange(0, list.length - 200);
      }
      await _box.put('notified_event_keys', list);
    }
  }

  Map<String, String> getLastScores() {
    final raw = _box.get('bg_last_scores', defaultValue: <String, String>{});
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v.toString()));
    }
    return {};
  }

  Future<void> saveLastScores(Map<String, String> scores) async {
    await _box.put('bg_last_scores', scores);
  }
}
