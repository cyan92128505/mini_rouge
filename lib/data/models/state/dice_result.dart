import 'package:freezed_annotation/freezed_annotation.dart';

import '../enums/dice_type.dart';

part 'dice_result.freezed.dart';
part 'dice_result.g.dart';

/// Result of a single dice roll
@freezed
class DiceResult with _$DiceResult {
  const factory DiceResult({
    /// The face value rolled (1-6)
    required int faceValue,

    /// Effective value after debuffs (can be different from face value)
    required int effectiveValue,

    /// Whether this die is a miss (effective value <= 1)
    required bool isMiss,

    /// Whether this die shows a success symbol (face value 5 or 6)
    required bool isSuccess,

    /// Whether this die is a critical (face value 6)
    required bool isCritical,

    /// Whether this die was rerolled
    @Default(false) bool wasRerolled,

    /// Type of this dice
    @Default(DiceType.character) DiceType type,
  }) = _DiceResult;

  const DiceResult._();

  /// Create a dice result from a raw roll
  factory DiceResult.fromRoll(
    int value, {
    bool hasReduceDebuff = false,
    DiceType type = DiceType.character,
  }) {
    final effective = hasReduceDebuff ? (value - 1).clamp(0, 6) : value;
    return DiceResult(
      faceValue: value,
      effectiveValue: effective,
      isMiss: effective <= 1,
      isSuccess: value >= 5, // Original value for success check
      isCritical: value == 6,
      wasRerolled: false,
      type: type,
    );
  }

  /// Create a rerolled version of this die
  DiceResult reroll(int newValue, {bool hasReduceDebuff = false}) {
    final effective = hasReduceDebuff ? (newValue - 1).clamp(0, 6) : newValue;
    return DiceResult(
      faceValue: newValue,
      effectiveValue: effective,
      isMiss: effective <= 1,
      isSuccess: newValue >= 5,
      isCritical: newValue == 6,
      wasRerolled: true,
      type: type,
    );
  }

  factory DiceResult.fromJson(Map<String, dynamic> json) =>
      _$DiceResultFromJson(json);
}
