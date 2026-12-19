import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_widgets.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});
  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _messageCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  String _category = 'bug';
  int _rating = 0;

  // Category ids, not labels. The stored ticket keeps the id so a report filed
  // in Arabic still reads as "bug" to whoever triages it; the label is resolved
  // per locale at render time.
  static const _categoryIds = [
    'bug',
    'suggestion',
    'ui',
    'performance',
    'other'
  ];

  @override
  void dispose() {
    _messageCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  String _labelFor(AppLocalizations? t, String id) => switch (id) {
        'bug' => t?.feedbackBug ?? 'Bug Report',
        'suggestion' => t?.feedbackSuggestion ?? 'Feature Suggestion',
        'ui' => t?.feedbackUi ?? 'UI/UX Feedback',
        'performance' => t?.feedbackPerformance ?? 'Performance Issue',
        _ => t?.feedbackOther ?? 'Other',
      };

  Future<void> _submit() async {
    final t = AppLocalizations.of(context);
    if (_messageCtrl.text.trim().isEmpty) {
      showErrorSnack(
          context, t?.feedbackEmptyMessage ?? 'Please enter your feedback');
      return;
    }
    final ticket = {
      'id': const Uuid().v4(),
      'category': _category,
      'rating': _rating,
      'message': _messageCtrl.text,
      'email': _emailCtrl.text,
      'ts': DateTime.now().toIso8601String(),
    };
    final box = Hive.box<dynamic>('feedback');
    await box.add(ticket);

    if (!mounted) return;
    showSuccessSnack(
        context, t?.feedbackThanks ?? 'Thank you for your feedback!');

    // Also hand the user a real email path. The previous version built a
    // `mailto:` to `support@productchat.app` — a domain with no DNS records at
    // all — and then never launched it, so the branch did nothing except
    // construct a dead URI.
    final emailUri = Uri(
      scheme: 'mailto',
      path: AppConstants.supportEmail,
      query: 'subject=${Uri.encodeComponent('Feedback: ${_labelFor(t, _category)}')}'
          '&body=${Uri.encodeComponent(_messageCtrl.text)}',
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri, mode: LaunchMode.externalApplication);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t?.feedbackTitle ?? 'Send Feedback')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(t?.feedbackIntro ?? 'Your feedback helps us improve',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 20),
          Text(t?.feedbackCategory ?? 'Category',
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _category,
            dropdownColor: AppColors.surfaceAlt,
            decoration: const InputDecoration(),
            items: _categoryIds
                .map((id) =>
                    DropdownMenuItem(value: id, child: Text(_labelFor(t, id))))
                .toList(),
            onChanged: (v) => setState(() => _category = v!),
          ),
          const SizedBox(height: 20),
          Text(t?.feedbackRate ?? 'Rate your experience',
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
                5,
                (i) => IconButton(
                      icon: Icon(
                        i < _rating ? Icons.star : Icons.star_border,
                        color: AppColors.warning,
                        size: 32,
                      ),
                      onPressed: () => setState(() => _rating = i + 1),
                    )),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _messageCtrl,
            maxLines: 6,
            decoration: InputDecoration(
              labelText: t?.feedbackMessage ?? 'Your message',
              hintText: t?.feedbackMessageHint ??
                  'Describe your feedback in detail...',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: t?.feedbackEmail ?? 'Email (optional)',
              hintText: t?.feedbackEmailHint ?? 'you@example.com',
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.send),
              label: Text(t?.feedbackSubmit ?? 'Submit'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
