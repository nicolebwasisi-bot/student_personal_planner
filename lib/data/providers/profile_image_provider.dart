import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Holds the picked avatar for this session only. Nothing here persists
/// or uploads anywhere, a teammate will point this at real storage later.
class ProfileImageNotifier extends StateNotifier<Uint8List?> {
  ProfileImageNotifier() : super(null);

  final _picker = ImagePicker();

  Future<void> pickFrom(ImageSource source) async {
    final file = await _picker.pickImage(source: source, maxWidth: 800, imageQuality: 85);
    if (file == null) return;
    state = await file.readAsBytes();
  }

  void remove() => state = null;
}

final profileImageProvider = StateNotifierProvider<ProfileImageNotifier, Uint8List?>((ref) {
  return ProfileImageNotifier();
});
