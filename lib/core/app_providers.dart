import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local_store.dart';
import '../data/quran_repository.dart';
import '../data/hadith_repository.dart';

final localStoreProvider = Provider<LocalStore>((ref) => LocalStore());
final quranRepositoryProvider = Provider<QuranRepository>((ref) => QuranRepository());
final hadithRepositoryProvider = Provider<HadithRepository>((ref) => HadithRepository(ref.read(localStoreProvider).database));
final lastPageProvider = StateProvider<int>((ref) => 1);
final selectedReciterProvider = StateProvider<String>((ref) => 'مشاري العفاسي');
final tasbihProvider = StateNotifierProvider<TasbihNotifier, int>((ref) => TasbihNotifier(ref.read(localStoreProvider)));

class TasbihNotifier extends StateNotifier<int> {
  TasbihNotifier(this.store) : super(store.sessionCount);
  final LocalStore store;
  void increment() {
    state++;
    store.setSessionCount(state);
    store.addLifetimeCount();
  }
  void reset() {
    state = 0;
    store.setSessionCount(0);
  }
}
