import 'dart:collection';

import 'package:archive/archive.dart';
import 'package:path/path.dart';
import 'package:remote_rift_utils/remote_rift_utils.dart';

import 'update_file_error.dart';

/// Checks that archive symlinks resolve within the allowed extraction directory.
///
/// The allowed directory is [outputPath], narrowed to [wrapperFolder] when supplied.
///
/// Throws [UpdateFileError.invalidArchive] for unresolved or unsafe links and for entries that
/// would be extracted through a symlink. The caller must first check that all entry paths are
/// inside the allowed directory.
void validateArchiveSymlinks(Archive archive, String outputPath, String? wrapperFolder) {
  if (!archive.any((entry) => entry.isSymbolicLink)) return;

  final boundary = normalize(join(outputPath, wrapperFolder ?? '.'));
  final entriesByPath = _indexArchiveEntries(archive, outputPath);
  final directoryPaths = _validateEntryDirectories(entriesByPath, boundary);
  _validateLinkTargets(entriesByPath, directoryPaths, boundary);
}

Map<String, ArchiveFile> _indexArchiveEntries(Archive archive, String outputPath) {
  final entriesByPath = <String, ArchiveFile>{};
  for (var entry in archive) {
    final path = normalize(join(outputPath, entry.name));
    // Replacing an entry at the same destination could hide a symlink from validation.
    if (entriesByPath.containsKey(path)) {
      throw UpdateFileError.invalidArchive;
    }
    entriesByPath[path] = entry;
  }
  return entriesByPath;
}

/// Returns directories available for link resolution, including parents implied by ZIP entries.
Set<String> _validateEntryDirectories(Map<String, ArchiveFile> entriesByPath, String boundary) {
  if (entriesByPath[boundary] case ArchiveFile(isSymbolicLink: true)) {
    // A symlink at the boundary could redirect every entry beneath it.
    throw UpdateFileError.invalidArchive;
  }

  final directoryPaths = <String>{boundary};
  for (var (path, entry) in entriesByPath.records) {
    if (entry.isDirectory && !entry.isSymbolicLink) {
      directoryPaths.add(path);
    }
    for (var parent = dirname(path); isWithin(boundary, parent); parent = dirname(parent)) {
      final parentEntry = entriesByPath[parent];
      if (parentEntry != null && (parentEntry.isFile || parentEntry.isSymbolicLink)) {
        // Extraction needs a real directory at each parent path.
        throw UpdateFileError.invalidArchive;
      }
      // An earlier entry already led us to check this directory's ancestors.
      if (!directoryPaths.add(parent)) break;
    }
  }
  return directoryPaths;
}

void _validateLinkTargets(
  Map<String, ArchiveFile> entriesByPath,
  Set<String> directoryPaths,
  String boundary,
) {
  for (var (path, entry) in entriesByPath.records) {
    if (!entry.isSymbolicLink) {
      continue;
    }

    final resolved = _resolveLinkTarget(path, boundary, entriesByPath, directoryPaths);
    if (!directoryPaths.contains(resolved) && !entriesByPath.containsKey(resolved)) {
      // Extraction would leave the symlink dangling.
      throw UpdateFileError.invalidArchive;
    }
  }
}

/// Resolves a symlink against the archive entries before any files are extracted.
String _resolveLinkTarget(
  String linkPath,
  String boundary,
  Map<String, ArchiveFile> entriesByPath,
  Set<String> directoryPaths,
) {
  var components = Queue.of([basename(linkPath)]);
  var currentPath = dirname(linkPath);
  var linksFollowed = 0;

  while (components.isNotEmpty) {
    if (!directoryPaths.contains(currentPath)) {
      // The remaining path can only continue from a directory.
      throw UpdateFileError.invalidArchive;
    }

    switch (components.removeFirst()) {
      case '.':
        continue;

      case '..':
        if (currentPath == boundary) {
          // Moving up from here would leave the allowed directory.
          throw UpdateFileError.invalidArchive;
        }
        currentPath = dirname(currentPath);

      case var component:
        final next = join(currentPath, component);
        final target = entriesByPath[next]?.symbolicLink;
        if (target == null) {
          currentPath = next;
          continue;
        }

        linksFollowed++;
        if (linksFollowed > 32) {
          // Bound traversal so a cycle cannot keep validation running.
          throw UpdateFileError.invalidArchive;
        }
        if (target.isEmpty || target.contains('\x00') || isAbsolute(target)) {
          // The target must be a valid path relative to the symlink's parent.
          throw UpdateFileError.invalidArchive;
        }

        final targetParts = split(normalize(target));
        // Keep the path after the symlink so validation checks the full destination.
        components = .of([...targetParts, ...components]);
    }
  }

  return currentPath;
}
