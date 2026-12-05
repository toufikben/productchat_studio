import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../core/feature_flags.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/beta_badge.dart';
import '../../widgets/floating_nav_bar.dart';
import '../../services/billing_service.dart';
import '../../services/error_l10n.dart';
import '../../models/edit_request.dart';
import '../../services/operation_gate.dart';
import '../../services/permission_service.dart';
import '../../services/compliance_service.dart';
import '../../services/product_fidelity_service.dart';
import '../../services/smart_analysis_service.dart';
import '../../services/smart_product_photo_engine.dart';
import '../checkup/checkup_l10n.dart';
import 'suggestion_l10n.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _picker = ImagePicker();
  final _analysis = SmartAnalysisService();
  String? _imagePath;
  String? _error;

  /// The pipeline step currently running, as an id (`remove_bg`, `inpaint`...).
  ///
  /// This used to share `_error`, which painted every progress message in the
  /// error colour: a pipeline working exactly as intended looked like it was
  /// failing the whole time.
  String? _step;

  /// The product-identity check from the last successful run.
  ///
  /// The pipeline has always computed this and then dropped it, so the user was
  /// told nothing about whether the edit preserved the product - the one claim
  /// that separates a product tool from a filter.
  FidelityResult? _fidelity;

  /// The marketplace check from the last successful run, and which marketplace.
  ComplianceResult? _compliance;
  String? _compliancePlatform;
  bool _busy = false;
  AnalysisResult? _analysisResult;

  @override
  void initState() {
    super.initState();
    // Listen to billing changes so the tier card updates without a rebuild.
    billingService.addListener(_onBillingChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) PermissionService.requestInitialPermissions(context);
    });
  }

  @override
  void dispose() {
    billingService.removeListener(_onBillingChanged);
    super.dispose();
  }

  void _onBillingChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _pickImage() async {
    setState(() {
      _error = null;
      _analysisResult = null;
    });
    final t = AppLocalizations.of(context);
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 4096,
        maxHeight: 4096,
        imageQuality: 95,
      );
      if (!mounted || image == null) return;
      setState(() => _imagePath = image.path);
      // Run smart analysis automatically after image selection.
      _runAnalysis(image.path);
    } catch (_) {
      if (mounted) setState(() => _error = t.chatPickFailed);
    }
  }

  Future<void> _runAnalysis(String path) async {
    final result = await _analysis.analyze(path);
    if (!mounted) return;
    setState(() => _analysisResult = result);
  }

  /// Removes the background, here, instead of opening the editor.
  ///
  /// The button said "Remove background (PatchMatch)" and did nothing of the
  /// kind: it pushed the editor with the photo loaded, leaving the user to find
  /// and press the background tool themselves. PatchMatch was also retired long
  /// ago - background removal is BiRefNet now - so the label named an algorithm
  /// the app no longer ships.
  ///
  /// The comment below used to explain that routing to the editor was
  /// deliberate, to pick up quota checks and watermarking. That was fixing the
  /// wrong half: the gate belongs here too, and [OperationGate] is where it
  /// lives, so the operation can run from this screen and still be charged and
  /// watermarked exactly like the same operation from the dashboard.
  Future<void> _runRemoveBg() async {
    final image = _imagePath;
    if (image == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });

    final result = await OperationGate().run(image, EditOp.removeBg);
    if (!mounted) return;

    setState(() {
      _busy = false;
      if (result.ok && result.outputPath != null) {
        _imagePath = result.outputPath;
        _error = null;
      } else {
        _error = localisedError(result.error, AppLocalizations.of(context),
            fallback: AppLocalizations.of(context).chatBgFailed);
      }
    });
  }

  Future<void> _runSmartProductPhoto() async {
    final image = _imagePath;
    if (image == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _step = null;
      _fidelity = null;
      _compliance = null;
      _compliancePlatform = null;
    });
    final result = await SmartProductPhotoEngine().run(
      image,
      onStep: (step) {
        if (mounted) setState(() => _step = step);
      },
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _step = null;
      if (result.ok && result.outputPath != null) {
        _imagePath = result.outputPath;
        _analysisResult = null;
        _error = null;
        _fidelity = result.fidelity;
        _compliance = result.compliance;
        _compliancePlatform = result.plan?.platform.name;
      } else {
        _error = localisedError(result.error, AppLocalizations.of(context),
            fallback: AppLocalizations.of(context).chatSmartFailed);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final navClearance = 12.0 + NavBarClearance.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(t.appName),
        actions: [
          IconButton(
            onPressed: () => context.push('/settings'),
            tooltip: t.navSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 24, 24, navClearance),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // A fixed preview height keeps the controls below it reachable:
              // the Smart suggestions card grows with however many findings the
              // analysis returns, and a flex-sized preview then pushed the last
              // button off screen.
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.28,
                child: _imagePath == null
                    ? Center(
                        child: Text(t.chatSelectToBegin),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child:
                            Image.file(File(_imagePath!), fit: BoxFit.contain),
                      ),
              ),
              // Smart analysis suggestions banner.
              if (_analysisResult != null &&
                  _analysisResult!.ok &&
                  _analysisResult!.suggestions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.chatSmartSuggestions,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          for (final s in _analysisResult!.suggestions)
                            Text(
                                '• ${s.titleFor(t)}: '
                                '${s.descriptionFor(t)}',
                                style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
              Card(
                child: ListTile(
                  leading: Icon(
                    billingService.proService.isPro
                        ? Icons.verified_outlined
                        : Icons.photo_outlined,
                  ),
                  title: Text(
                    billingService.proService.isPro
                        ? t.chatProEnabled
                        : t.settingsTierFree,
                  ),
                  subtitle: Text(
                    billingService.proService.isPro
                        ? t.chatProEnabledSub
                        // "PatchMatch only" named a background remover the app
                        // no longer contains, and it undersold the Free tier
                        // besides: Free can run any tool except the two Pro-only
                        // ones, limited by a monthly allowance rather than by
                        // tool. Saying otherwise made the app look smaller than
                        // it is.
                        : t.chatFreeSub(AppConstants.freeMonthlyQuota),
                  ),
                  trailing: billingService.proService.isPro
                      ? null
                      : Text(
                          '${billingService.freeQuota.remaining}/${AppConstants.freeMonthlyQuota}',
                        ),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(_error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
                ),
              if (_fidelity != null && !_busy)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _FidelityCard(result: _fidelity!),
                ),
              if (_compliance != null && !_busy)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ComplianceCard(
                    result: _compliance!,
                    platform: _compliancePlatform,
                  ),
                ),
              // Progress, not a failure: same slot, different colour, and the
              // step is worded here rather than by the service.
              if (_busy && _step != null && _error == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          smartStepLabel(t, _step) ?? t.processing,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface),
                        ),
                      ),
                    ],
                  ),
                ),
              Semantics(
                button: true,
                label:
                    _imagePath == null ? t.chatSelectImage : t.chatChangeImage,
                child: FilledButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo_library),
                  label: Text(_imagePath == null
                      ? t.chatSelectImage
                      : t.chatChangeImage),
                ),
              ),
              const SizedBox(height: 12),
              Semantics(
                button: true,
                label: t.chatRemoveBgHint,
                child: FilledButton.tonalIcon(
                  onPressed: _imagePath == null || _busy ? null : _runRemoveBg,
                  icon: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_fix_high),
                  label: Text(t.chatRemoveBg),
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                button: true,
                label: t.chatSmartPhotoHint,
                child: FilledButton.icon(
                  onPressed: _imagePath == null || _busy
                      ? null
                      : _runSmartProductPhoto,
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(t.chatSmartProductPhoto),
                ),
              ),
              if (FeatureFlags.isBeta('recipesAutomation'))
                Align(
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton.icon(
                        onPressed: () => context.push('/recipes'),
                        icon: const Icon(Icons.restaurant_menu),
                        label: Text(t.actionRecipes),
                      ),
                      BetaBadge(flagKey: 'recipesAutomation'),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Semantics(
                button: true,
                label: t.chatOpenEditor,
                child: FilledButton(
                  onPressed: _imagePath == null
                      ? null
                      : () => context.push(
                          '/editor?imagePath=${Uri.encodeComponent(_imagePath!)}'),
                  child: Text(t.chatOpenEditor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the product-identity check found.
///
/// Shown after every successful run because it is the useful claim: a filter
/// can recolour anything, but "the product is still the product" is what a
/// seller needs to know before publishing. The details stay collapsed unless
/// something moved, so a clean result costs one line.
class _FidelityCard extends StatefulWidget {
  const _FidelityCard({required this.result});

  final FidelityResult result;

  @override
  State<_FidelityCard> createState() => _FidelityCardState();
}

class _FidelityCardState extends State<_FidelityCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final r = widget.result;
    final details = t.fidelityDetails(r);
    final ok = r.status == FidelityStatus.pass;
    final color = ok
        ? AppColors.success
        : r.status == FidelityStatus.warning
            ? AppColors.warning
            : AppColors.danger;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ok ? Icons.verified_outlined : Icons.report_outlined,
                  size: 16, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t.fidelityHeadline(r),
                  style: TextStyle(
                      color: color, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              if (details.isNotEmpty)
                Semantics(
                  button: true,
                  label: t.fidelityShowDetails,
                  child: InkWell(
                    onTap: () => setState(() => _open = !_open),
                    child: Icon(
                      _open ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                      color: color,
                    ),
                  ),
                ),
            ],
          ),
          if (_open)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final line in details)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(line,
                          style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context).colorScheme.onSurface)),
                    ),
                  if (r.status == FidelityStatus.reject)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(t.smartErrFidelity,
                          style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context).colorScheme.error)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// What the marketplace check found, named for the marketplace it judged.
///
/// The pipeline ran this check and discarded the result, so a seller was never
/// told that their export would be rejected for size, background or format. A
/// pass costs one line; each blocking finding names itself and the fix.
class _ComplianceCard extends StatefulWidget {
  const _ComplianceCard({required this.result, this.platform});

  final ComplianceResult result;
  final String? platform;

  @override
  State<_ComplianceCard> createState() => _ComplianceCardState();
}

class _ComplianceCardState extends State<_ComplianceCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final r = widget.result;
    final name = widget.platform ?? 'Amazon';
    final color = r.passed ? AppColors.success : AppColors.warning;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(r.passed ? Icons.storefront_outlined : Icons.store_outlined,
                  size: 16, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  r.passed
                      ? t.compliancePassed(name)
                      : t.complianceNeedsWork(name),
                  style: TextStyle(
                      color: color, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              if (r.issues.isNotEmpty)
                Semantics(
                  button: true,
                  label: t.fidelityShowDetails,
                  child: InkWell(
                    onTap: () => setState(() => _open = !_open),
                    child: Icon(
                      _open ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                      color: color,
                    ),
                  ),
                ),
            ],
          ),
          if (_open)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final issue in r.issues)
                    if (t.complianceIssueLabel(issue) case final label?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(label,
                                style: TextStyle(
                                    fontSize: 11,
                                    color: issue.severity == 'error'
                                        ? Theme.of(context).colorScheme.error
                                        : Theme.of(context)
                                            .colorScheme
                                            .onSurface)),
                            if (t.complianceFixLabel(issue) case final fix?)
                              Text(fix,
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontStyle: FontStyle.italic,
                                      color: AppColors.textTertiary)),
                          ],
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
