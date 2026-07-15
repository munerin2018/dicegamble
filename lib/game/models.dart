// =============================================================
// models.dart
// サイコロギャンブルのデータと固定値。
//   ・乱数/的中判定/配当計算 は logic.dart
//   ・画面（賭け・演出・UI）は game_screen.dart
//   ・サイコロの描画は dice_painter.dart
// に分けています。
// =============================================================

// 賭けの種類。サイコロ2個の合計に対して賭ける。
//   low   … 小（合計 2〜6）  配当2倍
//   seven … 7（合計がちょうど7）配当5倍
//   high  … 大（合計 8〜12） 配当2倍
enum BetKind { low, seven, high }

// 賭け種類の日本語ラベル
extension BetKindLabel on BetKind {
  String get label {
    switch (this) {
      case BetKind.low:
        return '小 (2-6)';
      case BetKind.seven:
        return '7';
      case BetKind.high:
        return '大 (8-12)';
    }
  }
}

// ゲーム全体の設定値
class GameConfig {
  static const int startChips = 1000; // 初期チップ
  static const List<int> betUnits = [10, 50, 100]; // 賭け金の増減単位
}
