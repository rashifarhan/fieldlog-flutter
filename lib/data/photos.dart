import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/visit.dart';

class Photos {
  final picker = ImagePicker();
  File? _pending;
  Future<void> finish() async {
    final file = _pending;
    if (file == null) return;
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // A stale UUID cannot attach a photo to a different draft.
    }
    _pending = null;
  }

  Future<File> marker() async =>
      File('${(await getApplicationSupportDirectory()).path}/picker-id');
  Future<Uint8List?> pick(String id, ImageSource source) async {
    final file = await marker();
    await file.writeAsString(id, flush: true);
    _pending = file;
    try {
      final image = await picker.pickImage(
        source: source,
        maxWidth: 1400,
        maxHeight: 1400,
        imageQuality: 78,
        requestFullMetadata: false,
      );
      if (image != null) return await validate(image);
      await finish();
      return null;
    } catch (_) {
      await finish();
      rethrow;
    }
  }

  Future<Uint8List> validate(XFile file) async {
    if (await file.length() > 5000000) {
      throw const FormatException('Choose a photo of 5 MB or less.');
    }
    final bytes = await file.readAsBytes();
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    try {
      final image = await ui.ImageDescriptor.encoded(buffer);
      try {
        if (image.width * image.height > 16000000) {
          throw const FormatException('Choose a smaller photo.');
        }
        final codec = await image.instantiateCodec(targetWidth: 120);
        try {
          (await codec.getNextFrame()).image.dispose();
        } finally {
          codec.dispose();
        }
      } finally {
        image.dispose();
      }
    } finally {
      buffer.dispose();
    }
    return bytes;
  }

  Future<String?> recover(VisitRepository db) async {
    try {
      final file = await marker();
      final result = Platform.isAndroid
          ? await picker.retrieveLostData()
          : null;
      if (!await file.exists() && (result == null || result.isEmpty)) {
        return null;
      }
      _pending = file;
      final entry = await db.draft();
      if (entry == null ||
          result == null ||
          !await file.exists() ||
          await file.readAsString() != entry.id ||
          result.files?.isNotEmpty != true) {
        await finish();
        return entry == null
            ? null
            : 'Photo selection was interrupted. Check your draft before saving.';
      }
      final photo = await validate(result.files!.first);
      await db.saveDraft(entry.edit(photo: photo));
      await finish();
      return 'Shop photo recovered. Open Log visit to resume your draft.';
    } catch (_) {
      return 'Couldn’t restore the photo. Please choose it again.';
    }
  }
}
