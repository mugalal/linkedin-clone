import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final savedJobsProvider = StateProvider<Set<String>>((ref) => {});

class SavedJobsNotifier extends StateNotifier<Set<String>> {
  SavedJobsNotifier() : super({}) {
    _loadSavedJobs();
  }

  Future<void> _loadSavedJobs() async {
    final prefs = await SharedPreferences.getInstance();
    final savedJobs = prefs.getStringList('savedJobs')?.toSet() ?? {};
    state = savedJobs;
  }

  Future<void> toggleSaveJob(String jobId) async {
    final newState = {...state};
    if (newState.contains(jobId)) {
      newState.remove(jobId);
    } else {
      newState.add(jobId);
    }
    state = newState;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('savedJobs', newState.toList());
  }
}

final savedJobsNotifierProvider =
    StateNotifierProvider<SavedJobsNotifier, Set<String>>(
      (ref) => SavedJobsNotifier(),
    );

final isJobSavedProvider = Provider.family<bool, String>((ref, jobId) {
  return ref.watch(savedJobsNotifierProvider).contains(jobId);
});
