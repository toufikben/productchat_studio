import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/referral_service.dart';

class ReferralScreen extends StatefulWidget {
  const ReferralScreen({super.key});
  @override
  State<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends State<ReferralScreen> {
  final _ctrl = TextEditingController();
  late String _code;

  @override
  void initState() {
    super.initState();
    _code = ReferralService.getMyCode();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  /// Turns a machine status into a sentence.
  ///
  /// `ReferralResult.status` is one of "success", "invalid", "alreadyUsed",
  /// "ownCode", "limitReached". The screen used to pass it straight to a
  /// SnackBar, so a rejected code showed the literal word "alreadyUsed". The
  /// token still drives the branch; only the text the user reads is translated.
  String _statusText(AppLocalizations? t, ReferralResult result) =>
      switch (result.status) {
        'success' => t?.referralStatusSuccess(result.credits) ??
            'Code applied. ${result.credits} credits added.',
        'alreadyUsed' =>
          t?.referralStatusAlreadyUsed ?? 'You have already used that code.',
        'ownCode' => t?.referralStatusOwnCode ?? 'That is your own code.',
        'limitReached' => t?.referralStatusLimitReached ??
            'You have reached the referral limit.',
        _ => t?.referralStatusInvalid ?? 'That code is not valid.',
      };

  Future<void> _apply() async {
    final t = AppLocalizations.of(context);
    final result = await ReferralService.applyCode(_ctrl.text);
    if (!mounted) return;
    _ctrl.clear();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(_statusText(t, result))));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final count = ReferralService.getReferralCount();

    return Scaffold(
      appBar: AppBar(title: Text(t?.referralTitle ?? 'Invite Friends')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryGlow]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(t?.referralYourCode ?? 'Your personal code',
                    style: const TextStyle(color: Colors.white70)),
                Text(_code,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _code));
                      },
                      icon: const Icon(Icons.copy, color: Colors.white),
                    ),
                    FilledButton.icon(
                      onPressed: () => Share.share(
                          t?.referralShareMessage(
                                  ReferralService.inviteLink()) ??
                              'Try ProductChat Studio! '
                                  '${ReferralService.inviteLink()}'),
                      icon: const Icon(Icons.share),
                      label: Text(t?.referralShare ?? 'Share'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(t?.referralSuccesses(count) ?? 'Successful invites: $count'),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  maxLength: 8,
                  decoration: const InputDecoration(
                      hintText: 'ABCD1234', counterText: ''),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _apply,
                child: Text(t?.referralApply ?? 'Apply'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
