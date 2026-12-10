import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/data/data_directory.dart';

void main() {
  test('uses XDG_DATA_HOME when absolute', () {
    expect(
      resolveDataDirectory({'XDG_DATA_HOME': '/data', 'HOME': '/home/u'}),
      '/data/seaman',
    );
  });

  test('falls back to HOME/.local/share', () {
    expect(
      resolveDataDirectory({'HOME': '/home/u'}),
      '/home/u/.local/share/seaman',
    );
    expect(
      resolveDataDirectory({'XDG_DATA_HOME': '', 'HOME': '/home/u'}),
      '/home/u/.local/share/seaman',
    );
  });

  test('ignores a relative XDG_DATA_HOME, as the specification requires', () {
    expect(
      resolveDataDirectory({'XDG_DATA_HOME': 'data', 'HOME': '/home/u'}),
      '/home/u/.local/share/seaman',
    );
  });

  test('fails without an absolute HOME', () {
    expect(() => resolveDataDirectory({}), throwsStateError);
    expect(() => resolveDataDirectory({'HOME': 'rel'}), throwsStateError);
  });
}
