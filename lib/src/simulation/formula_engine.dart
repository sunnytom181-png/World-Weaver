typedef FormulaVariableResolver = Object? Function(String name);

class FormulaException implements Exception {
  const FormulaException(this.message, [this.offset]);

  final String message;
  final int? offset;

  @override
  String toString() => offset == null ? message : '$message（位置 ${offset! + 1}）';
}

class FormulaEngine {
  const FormulaEngine();

  Object? evaluate(
    String expression, {
    required FormulaVariableResolver resolveVariable,
  }) {
    final parser = _FormulaParser(
      _FormulaTokenizer(expression).tokenize(),
      resolveVariable,
    );
    return parser.parse();
  }

  bool evaluateBoolean(
    String expression, {
    required FormulaVariableResolver resolveVariable,
  }) {
    return truthy(evaluate(expression, resolveVariable: resolveVariable));
  }

  static bool truthy(Object? value) => switch (value) {
    null => false,
    bool item => item,
    num item => item != 0,
    String item => item.isNotEmpty,
    Iterable<Object?> item => item.isNotEmpty,
    Map<Object?, Object?> item => item.isNotEmpty,
    _ => true,
  };
}

enum _TokenKind {
  number,
  string,
  identifier,
  operator,
  leftParen,
  rightParen,
  comma,
  eof,
}

class _Token {
  const _Token(this.kind, this.lexeme, this.offset, [this.value]);

  final _TokenKind kind;
  final String lexeme;
  final int offset;
  final Object? value;
}

class _FormulaTokenizer {
  _FormulaTokenizer(this.source);

  final String source;
  int _index = 0;

  List<_Token> tokenize() {
    final tokens = <_Token>[];
    while (_index < source.length) {
      final code = source.codeUnitAt(_index);
      if (_isWhitespace(code)) {
        _index++;
        continue;
      }
      final offset = _index;
      if (_isDigit(code) ||
          (code == 0x2e &&
              _index + 1 < source.length &&
              _isDigit(source.codeUnitAt(_index + 1)))) {
        tokens.add(_number());
        continue;
      }
      if (_isIdentifierStart(code)) {
        tokens.add(_identifier());
        continue;
      }
      if (code == 0x22 || code == 0x27) {
        tokens.add(_string());
        continue;
      }
      switch (code) {
        case 0x28:
          tokens.add(_Token(_TokenKind.leftParen, '(', offset));
          _index++;
        case 0x29:
          tokens.add(_Token(_TokenKind.rightParen, ')', offset));
          _index++;
        case 0x2c:
          tokens.add(_Token(_TokenKind.comma, ',', offset));
          _index++;
        default:
          final operator = _operator();
          if (operator == null) {
            throw FormulaException('无法识别的字符“${source[_index]}”', _index);
          }
          tokens.add(operator);
      }
    }
    tokens.add(_Token(_TokenKind.eof, '', source.length));
    return tokens;
  }

  _Token _number() {
    final offset = _index;
    var hasDot = false;
    while (_index < source.length) {
      final code = source.codeUnitAt(_index);
      if (_isDigit(code)) {
        _index++;
        continue;
      }
      if (code == 0x2e && !hasDot) {
        hasDot = true;
        _index++;
        continue;
      }
      break;
    }
    if (_index < source.length &&
        (source.codeUnitAt(_index) == 0x65 ||
            source.codeUnitAt(_index) == 0x45)) {
      _index++;
      if (_index < source.length &&
          (source.codeUnitAt(_index) == 0x2b ||
              source.codeUnitAt(_index) == 0x2d)) {
        _index++;
      }
      while (_index < source.length && _isDigit(source.codeUnitAt(_index))) {
        _index++;
      }
    }
    final lexeme = source.substring(offset, _index);
    final value = num.tryParse(lexeme);
    if (value == null) throw FormulaException('数字格式无效', offset);
    return _Token(_TokenKind.number, lexeme, offset, value);
  }

  _Token _identifier() {
    final offset = _index++;
    while (_index < source.length &&
        _isIdentifierPart(source.codeUnitAt(_index))) {
      _index++;
    }
    final lexeme = source.substring(offset, _index);
    return _Token(_TokenKind.identifier, lexeme, offset);
  }

  _Token _string() {
    final offset = _index;
    final quote = source.codeUnitAt(_index++);
    final buffer = StringBuffer();
    while (_index < source.length) {
      final code = source.codeUnitAt(_index++);
      if (code == quote) {
        return _Token(
          _TokenKind.string,
          source.substring(offset, _index),
          offset,
          buffer.toString(),
        );
      }
      if (code == 0x5c) {
        if (_index >= source.length) {
          throw FormulaException('字符串转义不完整', _index - 1);
        }
        final escaped = source.codeUnitAt(_index++);
        buffer.writeCharCode(switch (escaped) {
          0x6e => 0x0a,
          0x72 => 0x0d,
          0x74 => 0x09,
          0x22 => 0x22,
          0x27 => 0x27,
          0x5c => 0x5c,
          _ => escaped,
        });
      } else {
        buffer.writeCharCode(code);
      }
    }
    throw FormulaException('字符串缺少结束引号', offset);
  }

  _Token? _operator() {
    const candidates = [
      '&&',
      '||',
      '==',
      '!=',
      '>=',
      '<=',
      '+',
      '-',
      '*',
      '/',
      '%',
      '>',
      '<',
      '!',
    ];
    for (final candidate in candidates) {
      if (source.startsWith(candidate, _index)) {
        final token = _Token(_TokenKind.operator, candidate, _index);
        _index += candidate.length;
        return token;
      }
    }
    return null;
  }
}

class _FormulaParser {
  _FormulaParser(this.tokens, this.resolveVariable);

  final List<_Token> tokens;
  final FormulaVariableResolver resolveVariable;
  int _current = 0;

  Object? parse() {
    final value = _or();
    if (!_check(_TokenKind.eof)) {
      throw FormulaException('表达式后存在多余内容', _peek.offset);
    }
    return value;
  }

  Object? _or() {
    var left = _and();
    while (_matchOperator('||')) {
      final right = _and();
      left = FormulaEngine.truthy(left) || FormulaEngine.truthy(right);
    }
    return left;
  }

  Object? _and() {
    var left = _equality();
    while (_matchOperator('&&')) {
      final right = _equality();
      left = FormulaEngine.truthy(left) && FormulaEngine.truthy(right);
    }
    return left;
  }

  Object? _equality() {
    var left = _comparison();
    while (_matchOperator('==', '!=')) {
      final operator = _previous.lexeme;
      final right = _comparison();
      left = operator == '==' ? left == right : left != right;
    }
    return left;
  }

  Object? _comparison() {
    var left = _term();
    while (_matchOperator('>', '>=', '<', '<=')) {
      final operator = _previous.lexeme;
      final right = _term();
      left = _compare(left, right, operator, _previous.offset);
    }
    return left;
  }

  Object? _term() {
    var left = _factor();
    while (_matchOperator('+', '-')) {
      final operator = _previous.lexeme;
      final right = _factor();
      if (operator == '+' && (left is String || right is String)) {
        left = '${left ?? ''}${right ?? ''}';
      } else {
        final operands = _numbers(left, right, _previous.offset);
        left = operator == '+'
            ? operands.$1 + operands.$2
            : operands.$1 - operands.$2;
      }
    }
    return left;
  }

  Object? _factor() {
    var left = _unary();
    while (_matchOperator('*', '/', '%')) {
      final operator = _previous.lexeme;
      final right = _unary();
      final operands = _numbers(left, right, _previous.offset);
      if ((operator == '/' || operator == '%') && operands.$2 == 0) {
        throw FormulaException('不能除以零', _previous.offset);
      }
      left = switch (operator) {
        '*' => operands.$1 * operands.$2,
        '/' => operands.$1 / operands.$2,
        '%' => operands.$1 % operands.$2,
        _ => throw StateError('unreachable'),
      };
    }
    return left;
  }

  Object? _unary() {
    if (_matchOperator('!')) {
      return !FormulaEngine.truthy(_unary());
    }
    if (_matchOperator('-')) {
      final value = _unary();
      if (value is! num) {
        throw FormulaException('负号只能用于数字', _previous.offset);
      }
      return -value;
    }
    if (_matchOperator('+')) {
      final value = _unary();
      if (value is! num) {
        throw FormulaException('正号只能用于数字', _previous.offset);
      }
      return value;
    }
    return _primary();
  }

  Object? _primary() {
    if (_match(_TokenKind.number, _TokenKind.string)) {
      return _previous.value;
    }
    if (_match(_TokenKind.identifier)) {
      final identifier = _previous;
      if (identifier.lexeme == 'true') return true;
      if (identifier.lexeme == 'false') return false;
      if (identifier.lexeme == 'null') return null;
      if (_match(_TokenKind.leftParen)) {
        return _call(identifier);
      }
      return resolveVariable(identifier.lexeme);
    }
    if (_match(_TokenKind.leftParen)) {
      final value = _or();
      _consume(_TokenKind.rightParen, '缺少右括号');
      return value;
    }
    throw FormulaException('此处需要数值、变量或括号', _peek.offset);
  }

  Object? _call(_Token identifier) {
    final arguments = <Object?>[];
    if (!_check(_TokenKind.rightParen)) {
      do {
        arguments.add(_or());
      } while (_match(_TokenKind.comma));
    }
    _consume(_TokenKind.rightParen, '函数调用缺少右括号');
    return _evaluateFunction(identifier, arguments);
  }

  Object? _evaluateFunction(_Token identifier, List<Object?> arguments) {
    final name = identifier.lexeme;
    switch (name) {
      case 'min':
      case 'max':
        if (arguments.length != 2 ||
            arguments[0] is! num ||
            arguments[1] is! num) {
          throw FormulaException('$name 需要两个数字参数', identifier.offset);
        }
        final left = arguments[0]! as num;
        final right = arguments[1]! as num;
        return name == 'min'
            ? (left < right ? left : right)
            : (left > right ? left : right);
      case 'abs':
        if (arguments.length != 1 || arguments.single is! num) {
          throw FormulaException('abs 需要一个数字参数', identifier.offset);
        }
        return (arguments.single! as num).abs();
      case 'clamp':
        if (arguments.length != 3 || arguments.any((item) => item is! num)) {
          throw FormulaException('clamp 需要三个数字参数', identifier.offset);
        }
        return (arguments[0]! as num).clamp(
          arguments[1]! as num,
          arguments[2]! as num,
        );
      default:
        throw FormulaException('不支持的函数“$name”', identifier.offset);
    }
  }

  bool _compare(Object? left, Object? right, String operator, int offset) {
    if (left is num && right is num) {
      return switch (operator) {
        '>' => left > right,
        '>=' => left >= right,
        '<' => left < right,
        '<=' => left <= right,
        _ => false,
      };
    }
    if (left is String && right is String) {
      final result = left.compareTo(right);
      return switch (operator) {
        '>' => result > 0,
        '>=' => result >= 0,
        '<' => result < 0,
        '<=' => result <= 0,
        _ => false,
      };
    }
    throw FormulaException('比较运算两侧必须是同类数字或文本', offset);
  }

  (num, num) _numbers(Object? left, Object? right, int offset) {
    if (left is! num || right is! num) {
      throw FormulaException('算术运算两侧必须是数字', offset);
    }
    return (left, right);
  }

  bool _match(_TokenKind first, [_TokenKind? second]) {
    if (_check(first) || (second != null && _check(second))) {
      _advance();
      return true;
    }
    return false;
  }

  bool _matchOperator(
    String first, [
    String? second,
    String? third,
    String? fourth,
  ]) {
    if (_peek.kind != _TokenKind.operator) return false;
    final value = _peek.lexeme;
    if (value == first ||
        value == second ||
        value == third ||
        value == fourth) {
      _advance();
      return true;
    }
    return false;
  }

  void _consume(_TokenKind kind, String message) {
    if (_check(kind)) {
      _advance();
      return;
    }
    throw FormulaException(message, _peek.offset);
  }

  bool _check(_TokenKind kind) => _peek.kind == kind;

  _Token _advance() {
    if (!_check(_TokenKind.eof)) _current++;
    return _previous;
  }

  _Token get _peek => tokens[_current];

  _Token get _previous => tokens[_current - 1];
}

bool _isWhitespace(int code) =>
    code == 0x20 || code == 0x09 || code == 0x0a || code == 0x0d;

bool _isDigit(int code) => code >= 0x30 && code <= 0x39;

bool _isIdentifierStart(int code) =>
    (code >= 0x41 && code <= 0x5a) ||
    (code >= 0x61 && code <= 0x7a) ||
    code == 0x5f ||
    code >= 0x80;

bool _isIdentifierPart(int code) =>
    _isIdentifierStart(code) || _isDigit(code) || code == 0x2e;
