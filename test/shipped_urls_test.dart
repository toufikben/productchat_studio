import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/core/constants.dart';

/// Every URL and mailbox the app ships must point at something that exists.
///
/// The previous release pointed the About screen's Website, Privacy and Terms
/// tiles at `https://productchat.app`, and the refund policy told users to write
/// to `support@productchat.app` / `refunds@productchat.app`. The domain has no
/// DNS records at all - NXDOMAIN on A, MX and NS - so all of it was dead in
/// every installed copy and no user could reach support or the policy.
///
/// A translator-localised or hand-edited URL has no compiler to catch it, so a
/// stale reference survives review and ships. These tests pin the *form* of each
/// value and grep the tree for leftovers; they do not touch the network, so they
/// stay deterministic in CI.
void main() {
  group('shipped URLs', () {
    const urls = [
      AppConstants.privacyPolicyUrl,
      AppConstants.termsOfServiceUrl,
      AppConstants.modelLicensesUrl,
      AppConstants.referralInviteBase,
    ];

    test('are absolute https URLs', () {
      for (final raw in urls) {
        final uri = Uri.parse(raw);
        expect(uri.scheme, 'https', reason: '$raw must be https');
        expect(uri.host, isNotEmpty, reason: '$raw must have a host');
        expect(uri.hasPort, isFalse, reason: '$raw must use the default port');
      }
    });

    test('live on a host that is not the dead product domain', () {
      // Kept as a literal assertion rather than a network call: the point is
      // that this specific host never comes back, not that some site answers.
      for (final raw in urls) {
        expect(Uri.parse(raw).host, isNot(contains('productchat.app')),
            reason: '$raw points at a domain with no DNS records');
      }
    });

    test('the policy and the invite page share the canonical host', () {
      final policy = Uri.parse(AppConstants.privacyPolicyUrl);
      final terms = Uri.parse(AppConstants.termsOfServiceUrl);
      final invite = Uri.parse(AppConstants.referralInviteBase);
      expect(terms.host, policy.host);
      expect(invite.host, policy.host,
          reason: 'one static site, so one host to keep alive');
    });

    test('the support address is a real mailbox, not the dead domain', () {
      expect(AppConstants.supportEmail, contains('@'));
      expect(AppConstants.supportEmail, isNot(contains('productchat.app')));
      final at = AppConstants.supportEmail.indexOf('@');
      expect(at, greaterThan(0));
      expect(AppConstants.supportEmail.substring(at + 1),
          isNot(contains(' ')));
    });
  });

  group('version constants', () {
    test('match pubspec.yaml', () {
      // About and Developer print AppConstants.appVersion; before this test they
      // said 1.0.2 while the artifact was 1.0.5, so a user reporting a bug named
      // a build that was never installed.
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final line = pubspec
          .split('\n')
          .firstWhere((l) => l.trimLeft().startsWith('version:'));
      final value = line.split(':').last.trim();
      final parts = value.split('+');
      expect(parts.first, AppConstants.appVersion,
          reason: 'pubspec version and AppConstants.appVersion disagree');
      expect(parts.length > 1 ? parts[1] : '', '${AppConstants.buildNumber}',
          reason: 'pubspec build number and AppConstants.buildNumber disagree');
    });
  });

  group('no dead references anywhere in the tree', () {
    test('lib/ and android/ do not mention the dead domain', () {
      // Scoped to lib/ and the manifest: tool/ contains historical generators
      // whose output was already corrected, and docs/ is prose.
      final roots = <Directory>[Directory('lib'), Directory('android')];
      final offenders = <String>[];

      for (final root in roots) {
        if (!root.existsSync()) continue;
        for (final entity in root.listSync(recursive: true)) {
          if (entity is! File) continue;
          final path = entity.path.replaceAll('\\', '/');
          if (!path.endsWith('.dart') &&
              !path.endsWith('.xml') &&
              !path.endsWith('.arb')) {
            continue;
          }
          final text = entity.readAsStringSync();
          // Only actionable references count. The dead domain is named in the
          // comments that explain why it was removed, and those must stay.
          for (final needle in [
            '://productchat.app',
            'host="productchat.app"',
            'refunds@productchat.app',
            'support@productchat.app',
          ]) {
            if (text.contains(needle)) {
              offenders.add('$path -> $needle');
            }
          }
        }
      }

      expect(offenders, isEmpty,
          reason: 'dead references shipped:\n${offenders.join('\n')}');
    });
  });
}
