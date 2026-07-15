// =============================================================
// game_screen.dart
// サイコロギャンブル本体（画面・賭け・演出・UI）。
//   ・賭け金と賭け種類（小/7/大）を選んでサイコロ2個を振る
//   ・合計が的中すればチップが増える（小・大=2倍、7=5倍）
//   ・チップが0になるとゲームオーバー
// 計算は logic.dart、サイコロの描画は dice_painter.dart に分けています。
// =============================================================

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'dice_painter.dart';
import 'logic.dart';
import 'models.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();

  int _chips = GameConfig.startChips; // 所持チップ
  int _bet = 50; // 現在の賭け金
  BetKind _kind = BetKind.low; // 現在の賭け種類

  int _die1 = 1; // サイコロの出目
  int _die2 = 1;
  bool _rolling = false; // 振っている最中か
  String _message = 'チップを賭けて、サイコロを振ろう！';

  Timer? _rollTimer;

  @override
  void dispose() {
    _rollTimer?.cancel();
    super.dispose();
  }

  // 賭け金を増減（1〜所持チップの範囲）
  void _changeBet(int delta) {
    if (_rolling) return;
    setState(() {
      _bet = (_bet + delta).clamp(1, _chips == 0 ? 1 : _chips);
    });
  }

  void _selectKind(BetKind k) {
    if (_rolling) return;
    setState(() => _kind = k);
  }

  // サイコロを振る（演出として目をパラパラ変えてから確定）
  void _roll() {
    if (_rolling || _chips <= 0) return;
    if (_bet > _chips) _bet = _chips;

    _rolling = true;
    _message = '…';
    setState(() {});

    int ticks = 0;
    _rollTimer = Timer.periodic(const Duration(milliseconds: 80), (t) {
      ticks++;
      // パラパラ表示（ランダムな目を見せる）
      _die1 = rollDie(_random);
      _die2 = rollDie(_random);

      // 一定回数で確定
      if (ticks >= 10) {
        t.cancel();
        _finishRoll();
      }
      setState(() {});
    });
  }

  // 出目を確定して精算する
  void _finishRoll() {
    final sum = _die1 + _die2;
    final win = isWin(_kind, sum);
    _chips = settle(_chips, _bet, _kind, sum);

    if (win) {
      final gain = _bet * (payoutMultiplier(_kind) - 1);
      _message = '🎉 的中！（合計 $sum）  +$gain チップ';
    } else {
      _message = '😢 はずれ（合計 $sum）  -$_bet チップ';
    }

    // チップが尽きたら終了メッセージ
    if (_chips <= 0) {
      _chips = 0;
      _message = '💥 チップがなくなりました。リセットして再挑戦！';
    } else if (_bet > _chips) {
      _bet = _chips; // 賭け金を所持チップ内に収める
    }

    _rolling = false;
    setState(() {});
  }

  void _reset() {
    if (_rolling) return;
    setState(() {
      _chips = GameConfig.startChips;
      _bet = 50;
      _kind = BetKind.low;
      _die1 = _die2 = 1;
      _message = 'チップを賭けて、サイコロを振ろう！';
    });
  }

  // -----------------------------------------------------------
  // 画面
  // -----------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B3A2B), // カジノ風の緑
      appBar: AppBar(
        title: const Text('サイコロギャンブル'),
        backgroundColor: const Color(0xFF14532D),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _reset,
            icon: const Icon(Icons.refresh),
            tooltip: 'リセット',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            _buildChips(),
            const SizedBox(height: 12),
            _buildDice(),
            const SizedBox(height: 8),
            _buildMessage(),
            const Spacer(),
            _buildBetKind(),
            const SizedBox(height: 12),
            _buildBetAmount(),
            const SizedBox(height: 12),
            _buildRollButton(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildChips() {
    return Text('💰 チップ：$_chips',
        style: const TextStyle(
            color: Colors.amber, fontSize: 26, fontWeight: FontWeight.bold));
  }

  Widget _buildDice() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _die(_die1),
        const SizedBox(width: 20),
        _die(_die2),
      ],
    );
  }

  Widget _die(int value) {
    return SizedBox(
      width: 72,
      height: 72,
      child: CustomPaint(painter: DicePainter(value: value)),
    );
  }

  Widget _buildMessage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(_message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 16)),
    );
  }

  // 賭け種類の選択（小 / 7 / 大）
  Widget _buildBetKind() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: BetKind.values.map((k) {
        final selected = _kind == k;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: ElevatedButton(
              onPressed: () => _selectKind(k),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    selected ? Colors.amber : Colors.white24,
                foregroundColor: selected ? Colors.black : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Column(
                children: [
                  Text(k.label,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${payoutMultiplier(k)}倍',
                      style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // 賭け金の調整
  Widget _buildBetAmount() {
    return Column(
      children: [
        Text('賭け金：$_bet',
            style: const TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final u in GameConfig.betUnits) ...[
              _betBtn('-$u', -u),
              const SizedBox(width: 4),
              _betBtn('+$u', u),
              const SizedBox(width: 10),
            ],
          ],
        ),
      ],
    );
  }

  Widget _betBtn(String label, int delta) {
    return ElevatedButton(
      onPressed: () => _changeBet(delta),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white12,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        minimumSize: const Size(0, 0),
      ),
      child: Text(label),
    );
  }

  Widget _buildRollButton() {
    return ElevatedButton.icon(
      onPressed: (_rolling || _chips <= 0) ? null : _roll,
      icon: const Icon(Icons.casino),
      label: const Text('サイコロを振る'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}
