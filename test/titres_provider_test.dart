import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:showflix/data/models/titre.dart';
import 'package:showflix/data/models/user_profile.dart';
import 'package:showflix/data/repositories/titre_repository.dart';
import 'package:showflix/providers/app_providers.dart';
import 'package:showflix/providers/auth_provider.dart';
import 'package:showflix/providers/titres_provider.dart';

void main() {
  test(
    'adding a title without a poster updates the list immediately',
    () async {
      final repository = _TitreRepository();
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith(_AuthenticatedNotifier.new),
          titreRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container.read(titresProvider.future);
      final titre = Titre(
        userId: 1,
        nom: 'Sans affiche',
        type: TitreType.film,
        genres: const ['Drame'],
        annee: 2026,
        duree: 90,
        plateforme: 'Autre',
        dateAjout: DateTime(2026),
      );

      await container.read(titresProvider.notifier).add(titre);

      final titles = container.read(titresProvider).requireValue;
      expect(titles.single.nom, 'Sans affiche');
      expect(titles.single.imagePath, isNull);
      expect(repository.getAllCalls, 1);
    },
  );
}

class _AuthenticatedNotifier extends AuthNotifier {
  @override
  UserProfile? build() => UserProfile(
    id: 1,
    pseudo: 'Test',
    passwordHash: 'hash',
    passwordSalt: 'salt',
    createdAt: DateTime(2026),
  );
}

class _TitreRepository implements TitreRepository {
  int getAllCalls = 0;

  @override
  Future<List<Titre>> getAll(int userId) async {
    getAllCalls++;
    return const [];
  }

  @override
  Future<Titre> insert(Titre titre) async => titre.copyWith(id: 1);

  @override
  Future<Titre?> getById(int id, int userId) async => null;

  @override
  Future<void> update(Titre titre) async {}

  @override
  Future<void> delete(int id, int userId) async {}

  @override
  Future<bool> hasDuplicate({
    required int userId,
    required String nom,
    required int annee,
    int? tmdbId,
  }) async => false;

  @override
  Future<bool> importTitre(Titre source, int userId) async => false;

  @override
  Future<void> deleteAllForUser(int userId) async {}
}
