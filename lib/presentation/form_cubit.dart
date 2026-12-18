import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../domain/visit.dart';

typedef FormStateData = ({
  Entry? entry,
  bool unreadable,
  bool saving,
  bool discarding,
  bool slow,
  String? error,
  String draftStatus,
  bool preparing,
  String? photoError,
});

class FormCubit extends Cubit<FormStateData> {
  FormCubit(this.db)
    : super((
        entry: null,
        unreadable: false,
        saving: false,
        discarding: false,
        slow: false,
        error: null,
        draftStatus: '',
        preparing: false,
        photoError: null,
      )) {
    restore();
  }
  final VisitRepository db;
  Entry? _entry;
  bool _unreadable = false,
      _saving = false,
      _discarding = false,
      _slow = false,
      _preparing = false;
  String? _error, _photoError;
  String _draftStatus = '';
  Timer? _debounce, _delay;
  Future<void> _queue = Future.value();
  void _publish() {
    if (!isClosed) {
      emit((
        entry: _entry,
        unreadable: _unreadable,
        saving: _saving,
        discarding: _discarding,
        slow: _slow,
        error: _error,
        draftStatus: _draftStatus,
        preparing: _preparing,
        photoError: _photoError,
      ));
    }
  }

  Future<void> restore() async {
    _unreadable = false;
    _publish();
    try {
      final saved = await db.draft();
      _entry = saved ?? Entry(const Uuid().v4());
      if (saved != null) _draftStatus = 'Draft restored';
    } catch (_) {
      _unreadable = true;
    }
    _publish();
  }

  void edit(Entry value) {
    if (_saving) return;
    _entry = value;
    _error = null;
    _discarding = false;
    _draftStatus = 'Saving draft…';
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), flush);
    _publish();
  }

  Future<bool> flush() async {
    // Keep draft may close the form only if this is still the latest edit.
    final snapshot = _entry;
    return await _writeDraft() && identical(snapshot, _entry) && !_saving;
  }

  Future<bool> _writeDraft() async {
    _debounce?.cancel();
    final value = _entry;
    if (value == null || _saving) return false;
    final work = _queue.then((_) => db.saveDraft(value));
    _queue = work.catchError((Object _) {});
    try {
      await work;
      if (identical(value, _entry)) _draftStatus = 'Draft saved';
      return true;
    } catch (_) {
      if (identical(value, _entry)) _draftStatus = "Couldn't save your latest changes. Keep this screen open and try again.";
      return false;
    } finally {
      _publish();
    }
  }

  Future<bool> submit({bool discard = false}) async {
    if (_saving || _preparing || _entry == null) return false;
    _saving = true;
    _discarding = discard;
    _error = null;
    _debounce?.cancel();
    _publish();
    _delay = Timer(const Duration(seconds: 3), () {
      _slow = true;
      _publish();
    });
    try {
      await _queue;
      if (discard) {
        await db.discard(_entry!.id);
      } else {
        // A failed promotion should restore the last keystroke or photo removal.
        if (_draftStatus != 'Draft saved' && _draftStatus != 'Draft restored') {
          try {
            await db.saveDraft(_entry!);
            _draftStatus = 'Draft saved';
          } catch (_) {
            _draftStatus = "Couldn't save your latest changes. Keep this screen open and try again.";
          }
        }
        await db.save(_entry!, DateTime.now());
      }
      return true;
    } catch (e) {
      _error = discard
          ? "Couldn't discard this draft. Try again."
          : e.toString().contains('database or disk is full')
          ? 'Your phone is out of storage. Free some space, then try again.'
          : "Couldn't save this visit. Your details are still here.";
      if (_draftStatus == 'Saving draft…') _draftStatus = 'Changes not saved';
      _saving = false;
      return false;
    } finally {
      _delay?.cancel();
      _slow = false;
      _publish();
    }
  }

  Future<void> photo(
    Future<Uint8List?> Function(String id) pick, {
    Future<void> Function()? onStored,
  }) async {
    if (_preparing || _saving) return;
    _preparing = true;
    _photoError = null;
    _publish();
    try {
      if (!await flush()) {
        _photoError = 'Save the draft before adding a photo.';
        return;
      }
      final bytes = await pick(_entry!.id);
      if (bytes != null && !isClosed) {
        edit(_entry!.edit(photo: bytes));
        // The photo is durable even if typing continued during the write.
        if (await _writeDraft()) await onStored?.call();
      }
    } on FormatException catch (e) {
      _photoError = e.message;
    } catch (_) {
      _photoError = 'Couldn’t add this photo. Choose another image or check camera access.';
    } finally {
      _preparing = false;
      _publish();
    }
  }

  void remove() {
    _photoError = null;
    edit(_entry!.edit(remove: true));
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    _delay?.cancel();
    return super.close();
  }
}
