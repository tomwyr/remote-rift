import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart';

import 'archive_validation.dart';
import 'platform.dart';
import 'update_file_error.dart';

class const FileUtils() {
  /// Returns the directory that can be replaced when installing an update.
  ///
  /// This is the app bundle on macOS and the executable's parent directory on Windows.
  String getApplicationDirectory() {
    final exeDir = File(Platform.resolvedExecutable).parent;

    switch (targetPlatform) {
      case .windows:
        return exeDir.path;
      case .macos:
        return exeDir.parent.parent.path;
    }
  }

  /// Returns the installed app's bundled `assets` directory within Flutter's asset tree.
  String getAssetsDirectory() {
    final exeDir = File(Platform.resolvedExecutable).parent;

    switch (targetPlatform) {
      case .windows:
        return join(exeDir.path, 'data', 'flutter_assets', 'assets');
      case .macos:
        final contentsPath = normalize(join(exeDir.path, '..'));
        return join(
          contentsPath,
          'Frameworks',
          'App.framework',
          'Resources',
          'flutter_assets',
          'assets',
        );
    }
  }

  /// Validates and extracts the ZIP at [zipPath], then returns [outputPath].
  ///
  /// If [wrapperFolder] is supplied, all entries must belong to that folder inside the ZIP.
  /// The caller is responsible for cleaning up [outputPath], including after extraction fails.
  Future<String> unzipFile({
    required String zipPath,
    required String outputPath,
    String? wrapperFolder,
    int maxEntries = 20000,
    int maxUncompressedBytes = 4 * 1024 * 1024 * 1024,
  }) async {
    final archive = await _readArchive(zipPath);

    _validateArchive(
      archive: archive,
      outputPath: outputPath,
      wrapperFolder: wrapperFolder,
      maxEntries: maxEntries,
      maxUncompressedBytes: maxUncompressedBytes,
    );

    validateArchiveSymlinks(archive, outputPath, wrapperFolder);

    await _writeArchive(zipPath, outputPath);
    return outputPath;
  }

  /// Copies the directory tree at [sourcePath] to [targetPath], preserving symlink targets.
  Future<void> copyDirectory({
    required String sourcePath,
    required String targetPath,
  }) async {
    final source = Directory(sourcePath);
    final target = Directory(targetPath);
    await target.create(recursive: true);

    // Following links during traversal would copy their targets and change the tree's layout.
    await for (var entity in source.list(recursive: true, followLinks: false)) {
      final relativePath = relative(entity.path, from: source.path);
      final destination = join(target.path, relativePath);
      switch (entity) {
        case File():
          final destinationFile = File(destination);
          await destinationFile.parent.create(recursive: true);
          await entity.copy(destinationFile.path);
        case Directory():
          await Directory(destination).create(recursive: true);
        case Link():
          final linkTarget = await entity.target();
          await Link(destination).create(linkTarget, recursive: true);
      }
    }
  }

  /// Reads ZIP entries for validation and closes the input stream before returning.
  Future<Archive> _readArchive(String zipPath) async {
    if (!zipPath.endsWith('.zip')) {
      throw UpdateFileError.invalidArchive;
    }
    final zip = File(zipPath);
    if (!await zip.exists()) {
      throw UpdateFileError.invalidArchive;
    }
    final input = InputFileStream(zipPath);
    try {
      return ZipDecoder().decodeStream(input);
    } finally {
      await input.close();
    }
  }

  /// Checks extraction destinations and limits how much data the ZIP can expand to.
  void _validateArchive({
    required Archive archive,
    required String outputPath,
    required String? wrapperFolder,
    required int maxEntries,
    required int maxUncompressedBytes,
  }) {
    if (archive.length > maxEntries) {
      // Many small entries can exhaust filesystem resources within the byte limit.
      throw UpdateFileError.invalidArchive;
    }

    var totalSize = 0;
    for (var entry in archive) {
      if (entry.name.isEmpty || isAbsolute(entry.name)) {
        throw UpdateFileError.invalidArchive;
      }

      final destination = normalize(join(outputPath, entry.name));
      if (!isWithin(outputPath, destination)) {
        // A relative entry path can still leave the extraction directory via '..'.
        throw UpdateFileError.invalidArchive;
      }

      if (wrapperFolder case var folder?) {
        final folderPath = normalize(join(outputPath, folder));
        if (destination != folderPath && !isWithin(folderPath, destination)) {
          throw UpdateFileError.invalidArchive;
        }
      }

      totalSize += entry.size;
      if (totalSize > maxUncompressedBytes) {
        // The extracted files can take up much more space than the compressed ZIP.
        throw UpdateFileError.invalidArchive;
      }
    }
  }

  Future<void> _writeArchive(String zipPath, String outputPath) async {
    await Directory(outputPath).create(recursive: true);
    await extractFileToDisk(zipPath, outputPath);
  }
}
