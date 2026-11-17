import 'package:elmedrassa_parents/api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ok = '{"v":1,"server":"https://api.exemple.mr/","login":"parent1@ecole.local","password":"abc123"}';

  test('QR valide', () {
    final q = QrAcces.parse(ok)!;
    expect(q.server, 'https://api.exemple.mr');
    expect(q.login, 'parent1@ecole.local');
    expect(q.password, 'abc123');
  });

  test('QR invalides refusés', () {
    expect(QrAcces.parse(null), isNull);
    expect(QrAcces.parse('pas du json'), isNull);
    expect(QrAcces.parse('{"v":2,"server":"https://a.mr","login":"a","password":"b"}'), isNull);
    expect(QrAcces.parse('{"v":1,"server":"ftp://a.mr","login":"a","password":"b"}'), isNull);
    expect(QrAcces.parse('{"v":1,"server":"https://a.mr","login":"","password":"b"}'), isNull);
    expect(QrAcces.parse('{"v":1,"server":"https://a.mr","login":"a"}'), isNull);
  });
}
