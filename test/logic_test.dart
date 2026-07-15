// ロジック（logic.dart）の自動テストです。

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:dicegamble/game/logic.dart';
import 'package:dicegamble/game/models.dart';

void main() {
  group('サイコロ', () {
    test('出目は必ず1〜6', () {
      final r = Random(1);
      for (int i = 0; i < 100; i++) {
        final v = rollDie(r);
        expect(v >= 1 && v <= 6, isTrue);
      }
    });
  });

  group('配当倍率', () {
    test('小・大は2倍、7は5倍', () {
      expect(payoutMultiplier(BetKind.low), 2);
      expect(payoutMultiplier(BetKind.high), 2);
      expect(payoutMultiplier(BetKind.seven), 5);
    });
  });

  group('的中判定', () {
    test('小は2〜6', () {
      expect(isWin(BetKind.low, 2), isTrue);
      expect(isWin(BetKind.low, 6), isTrue);
      expect(isWin(BetKind.low, 7), isFalse);
    });
    test('大は8〜12', () {
      expect(isWin(BetKind.high, 8), isTrue);
      expect(isWin(BetKind.high, 12), isTrue);
      expect(isWin(BetKind.high, 7), isFalse);
    });
    test('7はちょうど7だけ', () {
      expect(isWin(BetKind.seven, 7), isTrue);
      expect(isWin(BetKind.seven, 6), isFalse);
      expect(isWin(BetKind.seven, 8), isFalse);
    });
  });

  group('精算', () {
    test('小に的中すると賭け金ぶん増える（2倍）', () {
      // 100チップ・賭け50・小に賭けて合計4 → 純増50
      expect(settle(100, 50, BetKind.low, 4), 150);
    });
    test('7に的中すると賭け金×4増える（5倍）', () {
      expect(settle(100, 50, BetKind.seven, 7), 300);
    });
    test('はずれると賭け金を失う', () {
      expect(settle(100, 50, BetKind.low, 9), 50);
    });
  });
}
