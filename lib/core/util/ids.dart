/// A stable, positive 31-bit notification id derived from a message id
/// (FNV-1a), so the same message always cancels the same notification.
int notificationIdFor(String messageId) {
  var hash = 0x811c9dc5;
  for (final unit in messageId.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash & 0x7FFFFFFF;
}
