import '../../../core/util/format.dart';
import '../../messages/data/database.dart';

/// "You said this on 13 Oct, in the evening. He kept it 7 days."
String arrivalContext(Message m, DateTime now) {
  // He held it until it came back, not until you opened it.
  final kept = Fmt.span((m.deliveredAt ?? now).difference(m.createdAt));
  return 'You said this on ${Fmt.dayMonth(m.createdAt)}, '
      '${Fmt.partOfDay(m.createdAt)}. He kept it $kept.';
}

/// His one line after it plays. Short, second person, from the data.
/// Two beats, broken on purpose so the stencil never strands one word.
String hisLine(Message m, DateTime now) {
  final days = now.difference(m.createdAt).inDays;
  if (days >= 30) return 'A month on.\nIs it still you?';
  if (m.deliveryMode == DeliveryMode.random) return "You forgot.\nI didn't.";
  if (days < 1) return 'Same day.\nStill mean it?';
  return 'You meant it then.\nNow?';
}
