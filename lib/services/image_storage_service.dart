import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Copie les images choisies ou téléchargées dans le stockage privé de
/// l'application afin qu'elles restent disponibles hors ligne.
class ImageStorageService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickImage({
    String folder = 'posters',
    bool fromCamera = false,
  }) async {
    final file = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 88,
    );
    if (file == null) return null;
    return _copyToAppFolder(file.path, folder);
  }

  Future<String?> saveNetworkImage(
    String url, {
    String folder = 'posters',
  }) async {
    if (url.trim().isEmpty) return null;
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        return null;
      }
      final directory = await _folder(folder);
      final extension = _safeExtension(url);
      final destination = p.join(
        directory.path,
        '${DateTime.now().microsecondsSinceEpoch}$extension',
      );
      final file = File(destination);
      await file.writeAsBytes(response.bodyBytes, flush: true);
      return file.path;
    } catch (_) {
      return null;
    }
  }

  Future<String> _copyToAppFolder(String source, String folder) async {
    final directory = await _folder(folder);
    final extension = _safeExtension(source);
    final destination = p.join(
      directory.path,
      '${DateTime.now().microsecondsSinceEpoch}$extension',
    );
    final copied = await File(source).copy(destination);
    return copied.path;
  }

  Future<Directory> _folder(String folder) async {
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory(p.join(root.path, 'showflix', folder));
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  String _safeExtension(String path) {
    final extension = p.extension(path).toLowerCase();
    const allowed = {'.jpg', '.jpeg', '.png', '.webp', '.heic'};
    return allowed.contains(extension) ? extension : '.jpg';
  }

  Future<void> deleteIfLocal(String? path) async {
    if (path == null || path.isEmpty) return;
    if (!p.isAbsolute(path)) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Le fichier peut déjà avoir été supprimé par le système.
    }
  }
}
