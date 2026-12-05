import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../services/crash_reporting_service.dart';
import 'app_widgets.dart';

class ErrorBoundary extends StatefulWidget {
  final Widget child;
  final Widget? fallback;
  const ErrorBoundary({super.key, required this.child, this.fallback});

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  Object? _error;
  StackTrace? _stackTrace;
  ErrorWidgetBuilder? _previousErrorWidgetBuilder;

  @override
  void initState() {
    super.initState();
    _previousErrorWidgetBuilder = ErrorWidget.builder;
    ErrorWidget.builder = (details) {
      _logError(details.exception, details.stack);
      return widget.fallback ??
          _buildFallback(details.exception, details.stack);
    };
  }

  @override
  void dispose() {
    if (_previousErrorWidgetBuilder != null) {
      ErrorWidget.builder = _previousErrorWidgetBuilder!;
    }
    super.dispose();
  }

  void _logError(Object error, StackTrace? stack) {
    CrashReportingService.recordError(error, stack, context: 'widget');
    if (mounted)
      setState(() {
        _error = error;
        _stackTrace = stack;
      });
  }

  Widget _buildFallback(Object? error, StackTrace? stack) {
    // `of` may legitimately be null here: the boundary also catches errors
    // thrown above the MaterialApp, where there is no Localizations ancestor.
    final t = AppLocalizations.of(context);
    return Material(
      color: AppColors.bg,
      child: Center(
          child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AppIcons.circle(Icons.error_outline,
              size: 88, color: AppColors.danger),
          const SizedBox(height: 24),
          Text(t?.errorBoundaryTitle ?? 'Something went wrong',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text(
              t?.errorBoundaryBody ??
                  'We recorded the error. You can try again or restart the app.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            OutlinedButton.icon(
                onPressed: () => setState(() {
                      _error = null;
                      _stackTrace = null;
                    }),
                icon: const Icon(Icons.refresh),
                label: Text(t?.retry ?? 'Retry')),
            if (kDebugMode) ...[
              const SizedBox(width: 12),
              FilledButton.icon(
                  onPressed: () => _showDetails(error, stack),
                  icon: const Icon(Icons.bug_report),
                  label: Text(t?.debugDetails ?? 'Details')),
            ],
          ]),
        ]),
      )),
    );
  }

  void _showDetails(Object? error, StackTrace? stack) {
    final t = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t?.errorDetails ?? 'Error Details'),
        content: SingleChildScrollView(
            child: SelectableText(
                '${error ?? t?.errorUnknown ?? "Unknown"}\n\n${stack ?? t?.errorNoStack ?? "No stack trace"}',
                style: const TextStyle(fontSize: 11, fontFamily: 'monospace'))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t?.close ?? 'Close'))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      _error == null ? widget.child : _buildFallback(_error, _stackTrace);
}
