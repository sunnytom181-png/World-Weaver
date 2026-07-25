import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/simulation/formula_engine.dart';

void main() {
  const engine = FormulaEngine();
  const values = <String, Object?>{
    'treasury': 100,
    'stability': 60,
    'name': '北境',
    'tags.crisis': true,
  };

  Object? resolve(String name) => values[name];

  test('respects arithmetic and boolean precedence', () {
    expect(
      engine.evaluate(
        'treasury - 20 * 2 >= 60 && stability == 60',
        resolveVariable: resolve,
      ),
      isTrue,
    );
    expect(
      engine.evaluate('(treasury - 20) * 2', resolveVariable: resolve),
      160,
    );
  });

  test('supports strings, dotted variables, and built-in functions', () {
    expect(engine.evaluate('name + "共和国"', resolveVariable: resolve), '北境共和国');
    expect(
      engine.evaluate(
        'tags.crisis && clamp(stability + 50, 0, 100) == 100',
        resolveVariable: resolve,
      ),
      isTrue,
    );
    expect(
      engine.evaluate(
        'min(10, abs(-12)) + max(1, 3)',
        resolveVariable: resolve,
      ),
      13,
    );
  });

  test('reports invalid expressions and division by zero', () {
    expect(
      () => engine.evaluate('treasury +', resolveVariable: resolve),
      throwsA(isA<FormulaException>()),
    );
    expect(
      () => engine.evaluate('10 / 0', resolveVariable: resolve),
      throwsA(isA<FormulaException>()),
    );
  });
}
