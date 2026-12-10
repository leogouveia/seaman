import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/app/dconf_profile.dart';

void main() {
  bool check(
    Map<String, List<String>> files, [
    Map<String, String> environment = const {},
  ]) => canReadDconfAccent(
    environment: environment,
    readLines: (path) => files[path],
  );

  test('no profile file means the default user database', () {
    expect(check({}), isTrue);
  });

  test('accepts user-db and system-db sources, comments and blanks', () {
    expect(
      check({
        '/etc/dconf/profile/user': [
          '# comment',
          'user-db:user',
          '',
          'system-db:local # trailing',
        ],
      }),
      isTrue,
    );
  });

  test('rejects file-db sources as written by NixOS', () {
    expect(
      check({
        '/etc/dconf/profile/user': [
          'user-db:user',
          'file-db:/nix/store/abc-dconf-db',
        ],
      }),
      isFalse,
    );
  });

  test('the runtime profile takes precedence over /etc', () {
    expect(
      check(
        {
          '/run/user/1000/dconf/profile': ['user-db:user'],
          '/etc/dconf/profile/user': ['file-db:/x'],
        },
        {'XDG_RUNTIME_DIR': '/run/user/1000'},
      ),
      isTrue,
    );
  });

  test('honours DCONF_PROFILE as a path or a name', () {
    final files = {
      '/custom/profile': ['service-db:x'],
      '/etc/dconf/profile/work': ['user-db:user'],
      '/etc/dconf/profile/user': ['user-db:user'],
    };
    expect(check(files, {'DCONF_PROFILE': '/custom/profile'}), isFalse);
    expect(check(files, {'DCONF_PROFILE': 'work'}), isTrue);
  });

  test('searches XDG_DATA_DIRS after /etc', () {
    expect(
      check(
        {
          '/share/dconf/profile/user': ['file-db:/x'],
        },
        {'XDG_DATA_DIRS': '/share'},
      ),
      isFalse,
    );
  });
}
