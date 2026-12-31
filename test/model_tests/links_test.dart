import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/links.dart';

import '../setup/test_data/mock_links.dart';

void main() {
  group('Links Test -', () {
    test('fromJson', () {
      var _links = Links.fromJson(mockLinks);

      expect(_links, isInstanceOf<Links>());

      expect(_links.self, '{url}?page[number]=2');
      expect(_links.first, '{url}?page[number]=1');
      expect(_links.prev, '{url}?page[number]=1');
      expect(_links.next, '{url}?page[number]=3');
      expect(_links.last, '{url}?page[number]=3');
    });

    test('Reads the encoded page number before other query parameters', () {
      final links = Links.fromJson(mockLinks);
      links.next = '/projects?page%5Bnumber%5D=123&page%5Bsize%5D=5';

      expect(links.nextPageNumber, 123);
    });

    test('Returns null when there is no valid next page', () {
      final links = Links.fromJson(mockLinks);
      for (final link in [
        null,
        '?page[size]=5',
        '?page[number]=abc',
        '?page[number]=0',
      ]) {
        links.next = link;
        expect(links.nextPageNumber, isNull);
      }
    });
  });
}
