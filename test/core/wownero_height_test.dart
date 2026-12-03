import 'package:cw_core/get_height_by_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Wownero heights fall month by month, as the lookup requires', () {
    final heights = wowDates.values.toList();
    for (var i = 1; i < heights.length; i++) {
      expect(heights[i], lessThan(heights[i - 1]), reason: wowDates.keys.elementAt(i));
    }
  });

  test('a wallet made in late 2026 does not scan from 2023', () {
    expect(getWowneroHeightByDate(date: DateTime(2026, 11, 15)), 887339);
  });
}
