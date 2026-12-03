import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/app_bootstrap.dart';
import '../../../core/motion/motion_speed.dart';
import '../../../core/platform/system_appearance.dart';
import '../../../core/storage/preferences_repository.dart';
import '../../../core/theme/custom_theme.dart';
import '../../../core/theme/display_density.dart';
import '../../../core/theme/material_you.dart';
import '../../../core/theme/tokens/app_style.dart';

part 'theme_preferences_controller.g.dart';

@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  @override
  ThemeMode build() {
    final mode = ref.watch(appBootstrapProvider).themeMode;
    unawaited(SystemAppearance.apply(mode));
    return mode;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    unawaited(SystemAppearance.apply(mode));
    final repository = ref.read(preferencesRepositoryProvider);
    await repository.setThemeMode(mode.name);
  }
}

@Riverpod(keepAlive: true)
class DisplayDensityController extends _$DisplayDensityController {
  @override
  DisplayDensity build() => ref.watch(appBootstrapProvider).displayDensity;

  Future<void> setDensity(DisplayDensity density) async {
    state = density;
    final repository = ref.read(preferencesRepositoryProvider);
    await repository.setDisplayDensity(density.name);
  }
}

@Riverpod(keepAlive: true)
class MotionSpeedController extends _$MotionSpeedController {
  @override
  MotionSpeed build() => ref.watch(appBootstrapProvider).motionSpeed;

  Future<void> setSpeed(MotionSpeed speed) async {
    state = speed;
    motionSpeed = speed;
    final repository = ref.read(preferencesRepositoryProvider);
    await repository.setMotionSpeed(speed.name);
  }
}

/// A colour scheme id: [anchorSchemeId] or one of `appSchemes`.
@Riverpod(keepAlive: true)
class ColorSchemeController extends _$ColorSchemeController {
  @override
  String build() => ref.watch(appBootstrapProvider).colorScheme;

  Future<void> setScheme(String scheme) async {
    state = scheme;
    final repository = ref.read(preferencesRepositoryProvider);
    await repository.setColorScheme(scheme);
  }
}

/// Material You's colours while it is on, in place of the colour scheme;
/// null while it is off.
@Riverpod(keepAlive: true)
class MaterialYouController extends _$MaterialYouController {
  @override
  MaterialYou? build() => ref.watch(appBootstrapProvider).materialYou;

  Future<void> setEnabled(bool enabled) async {
    final repository = ref.read(preferencesRepositoryProvider);
    await repository.setMaterialYou(enabled);
    state = enabled ? await MaterialYou.load() : null;
  }
}

/// The custom theme pasted in Settings, over the colour scheme; null for none.
@Riverpod(keepAlive: true)
class CustomThemeController extends _$CustomThemeController {
  @override
  CustomTheme? build() => ref.watch(appBootstrapProvider).customTheme;

  /// Applies the theme in [json] and returns nothing, or returns what's
  /// wrong with it and changes nothing.
  Future<List<CustomThemeProblem>> apply(String json) async {
    final result = parseCustomTheme(json);
    if (!result.isOk) return result.problems;
    state = result.theme;
    await ref
        .read(preferencesRepositoryProvider)
        .setCustomTheme(result.theme!.encode());
    return const [];
  }

  Future<void> reset() async {
    state = null;
    await ref.read(preferencesRepositoryProvider).setCustomTheme(null);
  }
}
