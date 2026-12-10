import '../../data/quran_repository.dart';

class LoadQuranPage {
  const LoadQuranPage(this.repository);
  final QuranRepository repository;
  Future<QuranPage> call(int page) => repository.loadPage(page);
}
