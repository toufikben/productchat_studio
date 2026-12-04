import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants.dart';
import '../../core/feature_flags.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/beta_badge.dart';
import '../../widgets/floating_nav_bar.dart';
import '../../services/billing_service.dart';
import '../../services/error_messages.dart';
import '../../models/edit_request.dart';
import '../../services/operation_gate.dart';
import '../../services/permission_service.dart';
import '../../services/smart_analysis_service.dart';
import '../../services/smart_product_photo_engine.dart';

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
    } catch (error) {
      if (mounted) setState(() => _error = 'Unable to select image: $error');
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
        _error = friendlyError(result.error,
            fallback: 'Background removal failed.');
      }
    });
  }

  Future<void> _runSmartProductPhoto() async {
    final image = _imagePath;
    if (image == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await SmartProductPhotoEngine().run(
      image,
      onStep: (step) {
        if (mounted) setState(() => _error = step);
      },
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result.ok && result.outputPath != null) {
        _imagePath = result.outputPath;
        _analysisResult = null;
        _error = null;
      } else {
        _error = friendlyError(result.error,
            fallback: 'Smart Product Photo failed.');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final navClearance = 12.0 + NavBarClearance.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).appName),
        actions: [
          IconButton(
            onPressed: () => context.push('/settings'),
            tooltip: 'Settings',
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
                    ? const Center(
                        child: Text(
                            'Select a product image to begin Smart Analysis'))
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
                          const Text('Smart suggestions',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          for (final s in _analysisResult!.suggestions)
                            Text('• ${s.title}: ${s.description}',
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
                        ? 'Pro enabled'
                        : 'Free tier',
                  ),
                  subtitle: Text(
                    billingService.proService.isPro
                        ? 'All available local operations are enabled.'
                        // "PatchMatch only" named a background remover the app
                        // no longer contains, and it undersold the Free tier
                        // besides: Free can run any tool except the two Pro-only
                        // ones, limited by a monthly allowance rather than by
                        // tool. Saying otherwise made the app look smaller than
                        // it is.
                        : 'Any tool, ${AppConstants.freeMonthlyQuota} photos a '
                            'month \u2022 watermark',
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
              Semantics(
                button: true,
                label: _imagePath == null
                    ? 'Select product image'
                    : 'Change image',
                child: FilledButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo_library),
                  label: Text(_imagePath == null
                      ? 'Select product image'
                      : 'Change image'),
                ),
              ),
              const SizedBox(height: 12),
              Semantics(
                button: true,
                label: 'Remove the background from this photo',
                child: FilledButton.tonalIcon(
                  onPressed:
                      _imagePath == null || _busy ? null : _runRemoveBg,
                  icon: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_fix_high),
                  label: const Text('Remove background'),
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                button: true,
                label: 'Create a local smart product photo',
                child: FilledButton.icon(
                  onPressed: _imagePath == null || _busy
                      ? null
                      : _runSmartProductPhoto,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Smart Product Photo'),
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
                        label: const Text('Recipes'),
                      ),
                      BetaBadge(
                          message: FeatureFlags.flag('recipesAutomation')
                              .betaMessage),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Semantics(
                button: true,
                label: 'Open editor',
                child: FilledButton(
                  onPressed: _imagePath == null
                      ? null
                      : () => context.push(
                          '/editor?imagePath=${Uri.encodeComponent(_imagePath!)}'),
                  child: const Text('Open editor'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
