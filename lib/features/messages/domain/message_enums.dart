/// What kind of message you left.
enum MessageKind { voice, text }

/// Where his version of your words stands.
enum VoiceStatus { none, pending, ready, offline, failed }

/// How he brings it back.
enum DeliveryMode { keep, exact, random }

/// What you said after hearing it again.
enum Outcome { stillTrue, letGo }
