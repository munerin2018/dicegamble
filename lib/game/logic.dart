// =============================================================
// logic.dart
// サイコロギャンブルの計算部分（純粋なロジック）。
//   ・サイコロを振る（1〜6の乱数）
//   ・賭けの的中判定
//   ・配当倍率と精算（チップの増減）
// Flutter に依存しないので、test/logic_test.dart で検証できます。
// =============================================================

import 'dart:math';

import 'models.dart';

// サイコロ1個を振る（1〜6）。
int rollDie(Random random) => 1 + random.nextInt(6);

// 配当倍率を返す。
//   小/大 … 2倍、7 … 5倍
// （7は当たりにくいぶん配当を高くしている）
int payoutMultiplier(BetKind kind) {
  switch (kind) {
    case BetKind.low:
    case BetKind.high:
      return 2;
    case BetKind.seven:
      return 5;
  }
}

// 合計 sum がその賭けに的中したか。
bool isWin(BetKind kind, int sum) {
  switch (kind) {
    case BetKind.low:
      return sum >= 2 && sum <= 6;
    case BetKind.seven:
      return sum == 7;
    case BetKind.high:
      return sum >= 8 && sum <= 12;
  }
}

// 精算後のチップを返す。
//   当たり：賭け金 × (倍率 - 1) を得る（賭け金が倍率ぶんになって戻る純増分）
//   はずれ：賭け金を失う
int settle(int chips, int bet, BetKind kind, int sum) {
  if (isWin(kind, sum)) {
    return chips + bet * (payoutMultiplier(kind) - 1);
  }
  return chips - bet;
}
