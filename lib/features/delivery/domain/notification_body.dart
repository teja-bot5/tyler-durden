import '../../../core/util/format.dart';
import '../../messages/data/database.dart';

/// Title of every notification he sends.
const notificationTitle = 'Tyler';

/// "He has something from 13 Oct. 0:42." Built from data, never the content.
String notificationBody(Message message) {
  final from = 'He has something from ${Fmt.dayMonth(message.createdAt)}.';
  final ms = message.durationMs;
  if (message.kind == MessageKind.voice && ms != null) {
    return '$from ${Fmt.duration(ms)}.';
  }
  return from;
}
