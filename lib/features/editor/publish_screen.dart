import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/edit_request.dart';
import '../../models/platform_spec.dart';
import '../../services/compliance_service.dart';
import '../../services/error_l10n.dart';
import '../../services/operation_gate.dart';
import '../checkup/checkup_l10n.dart';

/// Prepares a photo for one marketplace and then proves it passes.
///
/// ## Why this screen exists at all
///
/// The app has been able to tell a seller that Amazon wants a white background
/// and 1000px since the compliance check was written. It could not do anything
/// about it. The advice was accurate and the seller had to leave the app to act
/// on it, which is where the task is abandoned.
///
/// ## Why it verifies immediately
///
/// Preparing the file and claiming it passes would be the same broken promise
/// in a new place. After the file is written it is run back through
/// `ComplianceService.check` against the *same* spec the preparation used, so
/// the screen shows a measurement rather than a slogan. The two agree by
/// construction: one writes the file, the other reads it.
///
/// ## Why the coverage warning is allowed to survive
///
/// Every marketplace has a floor for how much of the frame the product should
/// fill. Meeting it means cropping, and cropping a product is a worse outcome
/// than a warning - the seller loses part of the thing they are selling. So the
/// check reports it and the file is still usable; the seller decides whether to
/// reframe by hand.
class PublishScreen extends ConsumerStatefulWidget {
  const PublishScreen({super.key, required this.imagePath});

  final String imagePath;

  @override
  ConsumerState<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends ConsumerState<PublishScreen> {
  PlatformSpec _spec = PlatformSpec.amazon;

  bool _busy = false;
  String? _errorToken;
  String? _outputPath;
  ComplianceResult? _check;

  Future<void> _prepare() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _errorToken = null;
      _outputPath = null;
      _check = null;
    });

    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final gate = OperationGate();
    final block = gate.blockReason(EditOp.publish);
    if (block != null) {
      setState(() {
        _busy = false;
        _errorToken = block;
      });
      return;
    }

    final result = await gate.run(
      widget.imagePath,
      EditOp.publish,
      params: {'platform': _spec.name},
    );

    if (!mounted) return;

    if (!result.ok || result.outputPath == null) {
      setState(() {
        _busy = false;
        _errorToken = result.error ?? 'PUBLISH_FAILED';
      });
      messenger.showSnackBar(
        SnackBar(
          content: Text(localisedError(result.error, t)),
        ),
      );
      return;
    }

    // Read the file back and judge it against the same rules it was written
    // for. This is the step that turns "prepared" into "verified".
    final check = await ComplianceService().check(result.outputPath!, _spec);

    if (!mounted) return;
    setState(() {
      _busy = false;
      _outputPath = result.outputPath;
      _check = check;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final check = _check;

    return Scaffold(
      appBar: AppBar(title: Text(t.actionPublish)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text(
            t.publishChoosePlatform,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: 12),

          // Every marketplace is a real rulebook, so the choice is a spec and
          // not a label: picking "eBay" changes the minimum size, the shape and
          // the file cap this screen enforces.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final spec in PlatformSpec.all)
                ChoiceChip(
                  label: Text(spec.name),
                  selected: spec.name == _spec.name,
                  onSelected:
                      _busy ? null : (_) => setState(() => _spec = spec),
                ),
            ],
          ),

          const SizedBox(height: 16),
          _SpecCard(spec: _spec, t: t),

          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _busy ? null : _prepare,
            icon: _busy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.publish_outlined, size: 18),
            label: Text(_busy ? t.publishWorking : t.publishPrepare),
          ),

          if (_errorToken != null) ...[
            const SizedBox(height: 16),
            Text(
              localisedError(_errorToken, t, fallback: t.errorGeneric),
              style: const TextStyle(color: AppColors.danger),
            ),
          ],

          if (_outputPath != null) ...[
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(
                File(_outputPath!),
                fit: BoxFit.contain,
                // A yellow-and-black error box on a screen that just claimed
                // success would be the worst possible failure mode, so a
                // missing preview simply shows nothing.
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 16),
            _Verdict(check: check, spec: _spec, t: t),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.push('/editor', extra: _outputPath),
              icon: const Icon(Icons.tune, size: 18),
              label: Text(t.publishOpenInEditor),
            ),
          ],
        ],
      ),
    );
  }
}

/// The rules being enforced, stated before the work is done.
class _SpecCard extends StatelessWidget {
  const _SpecCard({required this.spec, required this.t});

  final PlatformSpec spec;
  final AppLocalizations t;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row(Icons.photo_size_select_large, t.publishRuleSize(spec.minSize)),
          _row(Icons.crop_square,
              spec.squareOnly ? t.publishRuleSquare : t.publishRuleAnyShape),
          _row(Icons.format_paint, t.publishRuleBackground(spec.bgHex)),
          _row(
              Icons.sd_storage_outlined, t.publishRuleFileSize(spec.maxFileMb)),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.textTertiary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
          ],
        ),
      );
}

/// What the check actually measured on the written file.
class _Verdict extends StatelessWidget {
  const _Verdict({required this.check, required this.spec, required this.t});

  final ComplianceResult? check;
  final PlatformSpec spec;
  final AppLocalizations t;

  @override
  Widget build(BuildContext context) {
    if (check == null) return const SizedBox.shrink();

    final issues = check!.issues;
    final headline =
        check!.passed ? t.compliancePassed(spec.name) : t.complianceIssues;
    final colour = check!.passed ? AppColors.success : AppColors.warning;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colour.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colour.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                check!.passed ? Icons.verified_outlined : Icons.info_outline,
                size: 18,
                color: colour,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  headline,
                  style: TextStyle(
                    color: colour,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          // A passing result can still carry warnings - coverage is one - and
          // hiding them would make "Ready for Amazon" a half-truth. The list is
          // shown either way; only the headline changes.
          for (final issue in issues)
            if (t.complianceIssueLabel(issue) case final label?)
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(fontSize: 12),
                    ),
                    if (t.complianceFixLabel(issue) case final fix?)
                      Text(
                        fix,
                        style: const TextStyle(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: AppColors.textTertiary,
                        ),
                      ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
