// 初期画面が表示されることを確認する簡単なテストです。

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dicegamble/main.dart';

void main() {
  testWidgets('初期チップと振るボタンが表示される', (WidgetTester tester) async {
    await tester.pumpWidget(const DiceGambleApp());
    await tester.pump();

    expect(find.text('💰 チップ：1000'), findsOneWidget);
    expect(find.text('サイコロを振る'), findsOneWidget);

    // タイマーが残らないように最後に空フレームを流す
    await tester.pumpWidget(const SizedBox());
  });
}
