import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talk_protocol/talk_protocol.dart';

/// Both chat markers and live push can invalidate the same open room.
/// A new listener always loads its own data and receives no past signals.
final photoNoteSignalsProvider = Provider.autoDispose
    .family<PhotoNoteSignals, ({String accountId, String roomToken})>((ref, _) {
      final signals = PhotoNoteSignals();
      ref.onDispose(signals.dispose);
      return signals;
    });

final class PhotoNoteSignals extends ChangeNotifier {
  void emit() => notifyListeners();
}

void deliverPhotoNoteSignal(
  Ref ref,
  String accountId,
  ConversationToken roomToken,
) {
  final provider = photoNoteSignalsProvider((
    accountId: accountId,
    roomToken: roomToken.value,
  ));
  if (ref.exists(provider)) {
    ref.read(provider).emit();
  }
}
