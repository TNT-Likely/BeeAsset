// BeeNumpad 单测 —— 纯逻辑（追加 / 退格 / 小数点 / 首位零 / 快捷加）。

import 'package:beeassets/widgets/bee_numpad.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpPad(
    WidgetTester tester, {
    required String value,
    required ValueChanged<String> onChanged,
    bool allowDecimal = true,
    int maxDecimals = 4,
    int maxIntegerDigits = 12,
    List<String> quickAmounts = const [],
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BeeNumpad(
            value: value,
            onChanged: onChanged,
            allowDecimal: allowDecimal,
            maxDecimals: maxDecimals,
            maxIntegerDigits: maxIntegerDigits,
            quickAmounts: quickAmounts,
          ),
        ),
      ),
    );
  }

  group('数字键', () {
    testWidgets('点 "1" → emit "1"', (t) async {
      String? out;
      await pumpPad(t, value: '', onChanged: (v) => out = v);
      await t.tap(find.text('1'));
      expect(out, '1');
    });

    testWidgets('value = "0" 时点 "5" → 替换为 "5"（不是 "05"）', (t) async {
      String? out;
      await pumpPad(t, value: '0', onChanged: (v) => out = v);
      await t.tap(find.text('5'));
      expect(out, '5');
    });

    testWidgets('已有 integer 达 maxIntegerDigits 时拒收', (t) async {
      var out = '12345';
      await pumpPad(
        t,
        value: out,
        onChanged: (v) => out = v,
        maxIntegerDigits: 5,
      );
      await t.tap(find.text('6'));
      expect(out, '12345', reason: '已满 5 位，点 6 无效');
    });
  });

  group('小数点', () {
    testWidgets('allowDecimal=false → 小数点键根本不渲染', (t) async {
      await pumpPad(t, value: '', onChanged: (_) {}, allowDecimal: false);
      expect(find.text('.'), findsNothing);
    });

    testWidgets('空值点 "." → 补 "0."', (t) async {
      String? out;
      await pumpPad(t, value: '', onChanged: (v) => out = v);
      await t.tap(find.text('.'));
      expect(out, '0.');
    });

    testWidgets('已有 "." 再点 "." → 拒绝', (t) async {
      var out = '1.5';
      await pumpPad(t, value: out, onChanged: (v) => out = v);
      await t.tap(find.text('.'));
      expect(out, '1.5');
    });

    testWidgets('到达 maxDecimals 后再点数字 → 拒绝', (t) async {
      var out = '1.234';
      await pumpPad(
        t,
        value: out,
        onChanged: (v) => out = v,
        maxDecimals: 3,
      );
      await t.tap(find.text('5'));
      expect(out, '1.234');
    });
  });

  group('退格', () {
    testWidgets('退格去最后一个字符', (t) async {
      String? out;
      await pumpPad(t, value: '123', onChanged: (v) => out = v);
      await t.tap(find.byIcon(Icons.backspace_outlined));
      expect(out, '12');
    });

    testWidgets('value 空时退格 no-op', (t) async {
      var called = false;
      await pumpPad(
        t,
        value: '',
        onChanged: (_) => called = true,
      );
      await t.tap(find.byIcon(Icons.backspace_outlined));
      expect(called, isFalse);
    });
  });

  group('快捷金额', () {
    testWidgets('"+100" 点一下 → 累加到当前值', (t) async {
      String? out;
      await pumpPad(
        t,
        value: '50',
        onChanged: (v) => out = v,
        quickAmounts: const ['+100'],
      );
      await t.tap(find.text('+100'));
      expect(out, '150');
    });

    testWidgets('空值 + "+100" → "100"', (t) async {
      String? out;
      await pumpPad(
        t,
        value: '',
        onChanged: (v) => out = v,
        quickAmounts: const ['+100'],
      );
      await t.tap(find.text('+100'));
      expect(out, '100');
    });
  });
}
