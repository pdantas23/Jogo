import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'settings_notifier.freezed.dart';

/// Estado das preferências do usuário.
@freezed
abstract class SettingsState with _$SettingsState {
  const factory SettingsState({
    @Default(true) bool soundEnabled,
    @Default(true) bool hapticEnabled,
    @Default(false) bool darkTheme,
  }) = _SettingsState;
}

/// Notifier de configurações — persiste em SharedPreferences.
class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState());

  static const _keySound = 'pref_sound';
  static const _keyHaptic = 'pref_haptic';
  static const _keyTheme = 'pref_dark_theme';

  /// Carrega preferências salvas.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    state = SettingsState(
      soundEnabled: prefs.getBool(_keySound) ?? true,
      hapticEnabled: prefs.getBool(_keyHaptic) ?? true,
      darkTheme: prefs.getBool(_keyTheme) ?? false,
    );
  }

  /// Alterna som.
  Future<void> toggleSound() async {
    final newVal = !state.soundEnabled;
    state = state.copyWith(soundEnabled: newVal);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySound, newVal);
  }

  /// Alterna haptic.
  Future<void> toggleHaptic() async {
    final newVal = !state.hapticEnabled;
    state = state.copyWith(hapticEnabled: newVal);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHaptic, newVal);
  }

  /// Alterna tema.
  Future<void> toggleTheme() async {
    final newVal = !state.darkTheme;
    state = state.copyWith(darkTheme: newVal);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyTheme, newVal);
  }
}

/// Provider de configurações.
final StateNotifierProvider<SettingsNotifier, SettingsState>
    settingsNotifierProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) => SettingsNotifier(),
);
