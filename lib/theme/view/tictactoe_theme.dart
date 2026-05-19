import 'dart:ui' show lerpDouble;

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:tictactoe/theme/cubit/theme_cubit.dart';

class TicTacToeThemeData {
  static final _light = ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    extensions: const [
      TicTacToeThemeExtension.light,
    ],
  );

  static final _dark = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    extensions: const [
      TicTacToeThemeExtension.dark,
    ],
  );

  static ThemeData get(TicTacToeTheme theme) => switch (theme) {
    TicTacToeTheme.light => _light,
    TicTacToeTheme.dark => _dark,
  };
}

extension TicTacToeThemeX on BuildContext {
  TicTacToeThemeExtension get boardTheme =>
      Theme.of(this).extension<TicTacToeThemeExtension>()!;
}

/// Theme extension for Tic-Tac-Toe game
class TicTacToeThemeExtension extends ThemeExtension<TicTacToeThemeExtension>
    with EquatableMixin {
  const TicTacToeThemeExtension({
    required this.boardCellBackground,
    required this.boardCellBorder,
    required this.xColor,
    required this.oColor,
    required this.winStatusColor,
    required this.drawStatusColor,
    this.cellBorderWidth = 1.5,
    this.cellBorderRadius = 8.0,
    this.symbolSize = 48.0,
  });
  final Color boardCellBackground;
  final Color boardCellBorder;
  final Color xColor;
  final Color oColor;
  final Color winStatusColor;
  final Color drawStatusColor;
  final double cellBorderWidth;
  final double cellBorderRadius;
  final double symbolSize;

  @override
  TicTacToeThemeExtension copyWith({
    Color? boardCellBackground,
    Color? boardCellBorder,
    Color? xColor,
    Color? oColor,
    Color? winStatusColor,
    Color? drawStatusColor,
    double? cellBorderWidth,
    double? cellBorderRadius,
    double? symbolSize,
  }) => TicTacToeThemeExtension(
    boardCellBackground: boardCellBackground ?? this.boardCellBackground,
    boardCellBorder: boardCellBorder ?? this.boardCellBorder,
    xColor: xColor ?? this.xColor,
    oColor: oColor ?? this.oColor,
    winStatusColor: winStatusColor ?? this.winStatusColor,
    drawStatusColor: drawStatusColor ?? this.drawStatusColor,
    cellBorderWidth: cellBorderWidth ?? this.cellBorderWidth,
    cellBorderRadius: cellBorderRadius ?? this.cellBorderRadius,
    symbolSize: symbolSize ?? this.symbolSize,
  );

  @override
  TicTacToeThemeExtension lerp(
    ThemeExtension<TicTacToeThemeExtension>? other,
    double t,
  ) {
    if (other is! TicTacToeThemeExtension) {
      return this;
    }

    return TicTacToeThemeExtension(
      boardCellBackground:
          Color.lerp(boardCellBackground, other.boardCellBackground, t) ??
          boardCellBackground,
      boardCellBorder:
          Color.lerp(boardCellBorder, other.boardCellBorder, t) ??
          boardCellBorder,
      xColor: Color.lerp(xColor, other.xColor, t) ?? xColor,
      oColor: Color.lerp(oColor, other.oColor, t) ?? oColor,
      winStatusColor:
          Color.lerp(winStatusColor, other.winStatusColor, t) ?? winStatusColor,
      drawStatusColor:
          Color.lerp(drawStatusColor, other.drawStatusColor, t) ??
          drawStatusColor,
      cellBorderWidth:
          lerpDouble(cellBorderWidth, other.cellBorderWidth, t) ??
          cellBorderWidth,
      cellBorderRadius:
          lerpDouble(cellBorderRadius, other.cellBorderRadius, t) ??
          cellBorderRadius,
      symbolSize: lerpDouble(symbolSize, other.symbolSize, t) ?? symbolSize,
    );
  }

  /// Default light theme
  static const TicTacToeThemeExtension light = TicTacToeThemeExtension(
    boardCellBackground: Color(0xFFF5F5F5),
    boardCellBorder: Color(0xFF333333),
    xColor: Color(0xFF2196F3),
    oColor: Color(0xFFFF9800),
    winStatusColor: Color(0xFF4CAF50),
    drawStatusColor: Color(0xFFFFC107),
  );

  /// Default dark theme
  static const TicTacToeThemeExtension dark = TicTacToeThemeExtension(
    boardCellBackground: Color(0xFF333333),
    boardCellBorder: Color(0xFFF5F5F5),
    xColor: Color(0xFF64B5F6),
    oColor: Color(0xFFFFB74D),
    winStatusColor: Color(0xFF81C784),
    drawStatusColor: Color(0xFFFFD54F),
  );

  @override
  List<Object?> get props => [
    boardCellBackground,
    boardCellBorder,
    xColor,
    oColor,
    winStatusColor,
    drawStatusColor,
    cellBorderRadius,
  ];
}
