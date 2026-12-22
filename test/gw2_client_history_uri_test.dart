import 'package:flutter_test/flutter_test.dart';
import 'package:gw2tp/api/gw2_client.dart';

void main() {
  group('priceHistoryUri', () {
    test('native calls gw2bltc directly', () {
      expect(
        HttpGw2Api.priceHistoryUri(19721, web: false).toString(),
        'https://www.gw2bltc.com/api/tp/chart/19721',
      );
    });

    test('web calls the same-origin proxy path', () {
      expect(
        HttpGw2Api.priceHistoryUri(
          19721,
          web: true,
          base: Uri.parse('https://tp.e401.org/'),
        ).toString(),
        'https://tp.e401.org/bltc/chart/19721',
      );
    });
  });
}
