import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/message_repository.dart';

/// Every message, newest first.
final messageListProvider = StreamProvider<List<Message>>((ref) {
  return ref.watch(messageRepositoryProvider).watchAll();
});

/// One message by id; null once it is gone.
final messageProvider = StreamProvider.family<Message?, String>((ref, id) {
  return ref.watch(messageRepositoryProvider).watch(id);
});

/// The id of the message just kept, so Home can play the Landing once.
class LandingNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void land(String id) => state = id;

  void clear() {
    if (ref.mounted) state = null;
  }
}

final landingProvider = NotifierProvider<LandingNotifier, String?>(
  LandingNotifier.new,
);
