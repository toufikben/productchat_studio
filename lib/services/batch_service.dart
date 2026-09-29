import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../models/edit_request.dart';
import '../models/edit_result.dart';
import 'ai_service.dart';
import 'billing_service.dart';
import 'history_service.dart';

typedef BatchProcessor = Future<EditResult> Function(
    String imagePath, EditOp operation);
typedef BatchCreditsSpender = Future<bool> Function(int credits);

enum BatchItemStatus { queued, processing, completed, failed, cancelled }

class BatchJob {
  final String input;
  final String? output;
  final String? error;
  final BatchItemStatus status;
  final int attempts;

  const BatchJob({
    required this.input,
    this.output,
    this.error,
    this.status = BatchItemStatus.queued,
    this.attempts = 0,
  });

  BatchJob copyWith(
          {String? output,
          String? error,
          BatchItemStatus? status,
          int? attempts}) =>
      BatchJob(
        input: input,
        output: output ?? this.output,
        error: error ?? this.error,
        status: status ?? this.status,
        attempts: attempts ?? this.attempts,
      );
}

class BatchProgress {
  final List<BatchJob> jobs;
  final int completed;
  final bool running;
  final bool paused;
  final bool cancelled;
  final int? currentIndex;
  final String? error;

  const BatchProgress({
    this.jobs = const [],
    this.completed = 0,
    this.running = false,
    this.paused = false,
    this.cancelled = false,
    this.currentIndex,
    this.error,
  });

  double get fraction => jobs.isEmpty ? 0 : completed / jobs.length;
  int get failedCount =>
      jobs.where((j) => j.status == BatchItemStatus.failed).length;
  int get cancelledCount =>
      jobs.where((j) => j.status == BatchItemStatus.cancelled).length;
}

class BatchService extends StateNotifier<BatchProgress> {
  BatchService({
    BatchProcessor? processor,
    bool? isPro,
    BatchCreditsSpender? creditsSpender,
  })  : _processor = processor ?? AiService().apply,
        _isProOverride = isPro,
        _spend = creditsSpender ?? billingService.spend,
        super(const BatchProgress());

  final BatchProcessor _processor;
  final BatchCreditsSpender _spend;
  final bool? _isProOverride;
  bool _pauseRequested = false;
  bool _cancelRequested = false;
  String? _stopReason;
  EditOp _operation = EditOp.removeBg;
  Future<void>? _runFuture;

  bool get _isPro => _isProOverride ?? billingService.proService.isPro;

  Future<void> processAll(List<String> inputs, {bool addShadow = false}) async {
    if (_runFuture != null) return;
    if (!_isPro) {
      state = const BatchProgress(
          error: 'Batch processing requires Pro or Lifetime.');
      return;
    }
    if (inputs.isEmpty) {
      state = const BatchProgress(error: 'Select at least one image.');
      return;
    }
    if (inputs.length > AppConstants.maxBatchImages) {
      state = const BatchProgress(
          error: 'Batch is limited to 100 images per operation.');
      return;
    }
    _operation = addShadow ? EditOp.shadow : EditOp.removeBg;
    _pauseRequested = false;
    _cancelRequested = false;
    _stopReason = null;
    state = BatchProgress(
        jobs: inputs.map((p) => BatchJob(input: p)).toList(), running: true);
    final run = _runQueue();
    _runFuture = run;
    try {
      await run;
    } finally {
      _runFuture = null;
    }
  }

  Future<void> _runQueue() async {
    final jobs = [...state.jobs];
    for (var i = 0; i < jobs.length; i++) {
      while (_pauseRequested && !_cancelRequested) {
        state = BatchProgress(
            jobs: List.unmodifiable(jobs),
            completed: _completed(jobs),
            running: true,
            paused: true,
            currentIndex: i);
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      if (_cancelRequested) {
        for (var j = i; j < jobs.length; j++) {
          if (jobs[j].status == BatchItemStatus.queued)
            jobs[j] = jobs[j].copyWith(status: BatchItemStatus.cancelled);
        }
        break;
      }
      if (jobs[i].status == BatchItemStatus.completed) continue;
      jobs[i] = jobs[i].copyWith(
          status: BatchItemStatus.processing, attempts: jobs[i].attempts + 1);
      _publish(jobs, currentIndex: i, running: true);
      try {
        if (!await File(jobs[i].input).exists())
          throw StateError('Input not found');
        final result = await _processor(jobs[i].input, _operation);
        if (!result.ok || result.outputPath == null)
          throw StateError(result.error ?? 'Image operation failed');
        if (!await _spend(result.creditsUsed)) {
          _stopReason = 'Ran out of credits — batch stopped.';
          _cancelRequested = true;
          jobs[i] = jobs[i]
              .copyWith(error: _stopReason, status: BatchItemStatus.failed);
        } else {
          jobs[i] = jobs[i].copyWith(
              output: result.outputPath,
              error: null,
              status: BatchItemStatus.completed);
          await historyService.record(
              path: result.outputPath!, operation: _operation.name);
        }
      } catch (e) {
        jobs[i] = jobs[i].copyWith(error: '$e', status: BatchItemStatus.failed);
      } finally {
        _publish(jobs,
            currentIndex: null,
            running: i + 1 < jobs.length && !_cancelRequested);
      }
    }
    state = BatchProgress(
      jobs: List.unmodifiable(jobs),
      completed: _completed(jobs),
      running: false,
      paused: false,
      cancelled: _cancelRequested,
      error: _stopReason,
    );
  }

  void _publish(List<BatchJob> jobs,
      {required int? currentIndex, required bool running}) {
    state = BatchProgress(
      jobs: List.unmodifiable(jobs),
      completed: _completed(jobs),
      running: running,
      paused: _pauseRequested && running,
      cancelled: _cancelRequested,
      currentIndex: currentIndex,
    );
  }

  int _completed(List<BatchJob> jobs) => jobs
      .where((j) =>
          j.status == BatchItemStatus.completed ||
          j.status == BatchItemStatus.failed ||
          j.status == BatchItemStatus.cancelled)
      .length;

  void pause() {
    if (state.running) _pauseRequested = true;
  }

  void resume() {
    _pauseRequested = false;
    if (state.running)
      _publish([...state.jobs],
          currentIndex: state.currentIndex, running: true);
  }

  void cancel() {
    if (state.running) _cancelRequested = true;
  }

  Future<void> retryFailed() async {
    if (state.running || !_isPro) return;
    final failed = state.jobs
        .where((j) => j.status == BatchItemStatus.failed)
        .map((j) => j.input)
        .toList();
    if (failed.isEmpty) return;
    await processAll(failed, addShadow: _operation == EditOp.shadow);
  }

  Future<void> retrySingle(int index) async {
    if (state.running || index < 0 || index >= state.jobs.length) return;
    final job = state.jobs[index];
    if (job.status != BatchItemStatus.failed) return;
    await processAll([job.input], addShadow: _operation == EditOp.shadow);
  }

  void removeItem(int index) {
    if (state.running || index < 0 || index >= state.jobs.length) return;
    final jobs = [...state.jobs]..removeAt(index);
    state = BatchProgress(
        jobs: List.unmodifiable(jobs), completed: _completed(jobs));
  }

  void clearCompleted() {
    if (state.running) return;
    final jobs =
        state.jobs.where((j) => j.status != BatchItemStatus.completed).toList();
    state = BatchProgress(
        jobs: List.unmodifiable(jobs), completed: _completed(jobs));
  }

  void reset() {
    if (state.running) return;
    state = const BatchProgress();
  }
}

final batchProvider =
    StateNotifierProvider<BatchService, BatchProgress>((_) => BatchService());
