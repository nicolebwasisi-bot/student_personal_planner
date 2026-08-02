import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Resets every cold start since this build has no local storage yet.
/// A teammate wiring up shared_preferences later just needs to swap what
/// backs this one value.
final hasSeenOnboardingProvider = StateProvider<bool>((ref) => false);
