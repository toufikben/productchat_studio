import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:uuid/uuid.dart';
import '../../models/edit_request.dart';
import '../../services/ai/lighting_engine.dart';
import '../../services/ai_service.dart';
import '../../services/billing_service.dart';
import '../../services/operation_gate.dart';
import '../../services/product_fidelity_service.dart';
import '../../services/seika_service.dart';
import '../../services/smart_analysis_service.dart';
import '../../services/storage_service.dart';

class ChatMessage {
  final String id, role, text;
  final DateTime at;
  ChatMessage({required this.role, required this.text})
      : id = const Uuid().v4(),
        at = DateTime.now();
}

class ChatState {
  final List<ChatMessage> messages;
  final String? imagePath, lastError;
  final bool busy;
  final int credits;
  final AnalysisResult? analysisResult;
  final FidelityResult? lastFidelity;

  const ChatState({
    this.messages = const [],
    this.imagePath,
    this.lastError,
    this.busy = false,
    this.credits = 0,
    this.analysisResult,
    this.lastFidelity,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    String? imagePath,
    String? lastError,
    bool? busy,
    int? credits,
    AnalysisResult? analysisResult,
    FidelityResult? lastFidelity,
    bool clearAnalysis = false,
  }) =>
      ChatState(
        messages: messages ?? this.messages,
        imagePath: imagePath ?? this.imagePath,
        lastError: lastError,
        busy: busy ?? this.busy,
        credits: credits ?? this.credits,
        analysisResult:
            clearAnalysis ? null : (analysisResult ?? this.analysisResult),
        lastFidelity: lastFidelity ?? this.lastFidelity,
      );
}

class ChatController extends StateNotifier<ChatState> {
  ChatController({String? imagePath, BillingService? billing})
      : _billing = billing ?? billingService,
        super(ChatState(imagePath: imagePath)) {
    _init();
  }

  final BillingService _billing;
  final _gate = OperationGate();
  final _border = BorderCutService();
  final _seika = SeikaService();
  final _ai = AiService();
  final _lighting = LightingEngine();
  final _fidelity = ProductFidelityService();
  final _export = ExportService();
  final _smart = SmartAnalysisService();
  final _stt = SpeechToText();

  bool get _isPro => _billing.proService.isPro;

  Future<void> _init() async {
    state = state.copyWith(
      credits: _billing.credits,
      messages: [
        ChatMessage(
            role: 'assistant',
            text: 'Welcome! Upload a product photo and I\'ll analyze it.'),
      ],
    );
  }

  Future<void> pickImage() async {
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 95);
    if (x == null) return;

    state = state.copyWith(
      imagePath: x.path,
      lastError: null,
      messages: [
        ...state.messages,
        ChatMessage(role: 'user', text: '📎 Image uploaded'),
      ],
    );

    final analysis = await _smart.analyze(x.path);
    if (!mounted) return;
    state = state.copyWith(analysisResult: analysis);
  }

  Future<void> dismissAnalysis() async {
    state = state.copyWith(clearAnalysis: true);
  }

  Future<EditResult> dispatch(EditRequest request) async {
    if (state.imagePath == null || state.imagePath!.trim().isEmpty) {
      return const EditResult.failure('Select an image first');
    }
    if ((request.op == EditOp.inpaint || request.op == EditOp.conversational) &&
        (request.params['maskPath'] as String?)?.trim().isEmpty != false) {
      return const EditResult.failure('A real mask is required');
    }
    return _dispatch(request);
  }

  Future<void> voiceInput() async {
    if (!await _stt.initialize()) return;
    await _stt.listen(onResult: (r) {
      if (r.finalResult) submit(r.recognizedWords);
    });
  }

  Future<void> submit(String text) async {
    if (text.trim().isEmpty) return;
    state = state.copyWith(messages: [
      ...state.messages,
      ChatMessage(role: 'user', text: text),
    ]);

    if (state.imagePath == null) {
      state = state.copyWith(messages: [
        ...state.messages,
        ChatMessage(role: 'assistant', text: 'Upload an image first 📸'),
      ]);
      return;
    }

    final req = _parse(text);

    // Same gate the editor and the dashboard use. Previously the chat checked
    // `credits`, which a free user never has, so its gate silently never fired
    // on the free path and the failure surfaced later as "credits changed
    // before the operation completed" — a message about a race that never
    // happened.
    final block = _gate.blockReason(req.op);
    if (block != null) {
      state = state.copyWith(messages: [
        ...state.messages,
        ChatMessage(role: 'assistant', text: block),
      ]);
      return;
    }

    state = state.copyWith(busy: true, lastError: null);
    final isPro = _isPro;
    var charged = false;
    var chargedFree = false;
    var cost = 0;
    if (isPro) {
      cost = OperationGate.costOf(req.op);
      if (cost > 0) {
        charged = await _billing.spend(cost);
        state = state.copyWith(credits: _billing.credits);
        if (!charged) {
          state = state.copyWith(
            busy: false,
            messages: [
              ...state.messages,
              ChatMessage(
                  role: 'assistant',
                  text: 'Need $cost credits. You have ${_billing.credits}.'),
            ],
          );
          return;
        }
      }
    } else {
      chargedFree = await _billing.freeQuota.consume();
      if (!chargedFree) {
        state = state.copyWith(
          busy: false,
          messages: [
            ...state.messages,
            ChatMessage(
                role: 'assistant',
                text: 'Free monthly quota is exhausted. '
                    'Upgrade to Pro to continue.'),
          ],
        );
        return;
      }
    }

    try {
      final before = state.imagePath!;
      final res = await _dispatch(req);
      if (res.ok && res.outputPath != null) {
        final fidelity = await _fidelity.check(
          originalPath: before,
          editedPath: res.outputPath!,
        );

        storageService.addHistory({
          'input': before,
          'output': res.outputPath,
          'op': req.op.name,
          'ts': DateTime.now().toIso8601String(),
        });

        state = state.copyWith(
          imagePath: res.outputPath,
          credits: _billing.credits,
          lastFidelity: fidelity,
          clearAnalysis: true,
          messages: [
            ...state.messages,
            ChatMessage(
              role: 'assistant',
              text: '✅ Done in ${res.duration?.inMilliseconds ?? 0}ms',
            ),
          ],
        );
      } else {
        await _refund(
          isPro: isPro,
          charged: charged,
          cost: cost,
          chargedFree: chargedFree,
        );
        state = state.copyWith(
          credits: _billing.credits,
          lastError: res.error,
          messages: [
            ...state.messages,
            ChatMessage(
                role: 'assistant',
                text: '❌ ${res.error ?? 'Unknown'} (refunded)'),
          ],
        );
      }
    } catch (e) {
      await _refund(
        isPro: isPro,
        charged: charged,
        cost: cost,
        chargedFree: chargedFree,
      );
      state = state.copyWith(
        lastError: '$e',
        credits: _billing.credits,
      );
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  /// Returns whatever was charged for an operation that then failed.
  ///
  /// Both currencies have to come back, not just credits: a free user's failed
  /// edit used to consume one of their three monthly operations for no result.
  Future<void> _refund({
    required bool isPro,
    required bool charged,
    required int cost,
    required bool chargedFree,
  }) async {
    if (isPro && charged && cost > 0) {
      await _billing.grantCredits(cost);
    }
    if (chargedFree) {
      await _billing.freeQuota.refundOne();
    }
  }

  EditRequest _parse(String t) {
    final s = t.toLowerCase();
    if (s.contains('background') || s.contains('bg') || s.contains('خلفية')) {
      return const EditRequest(op: EditOp.removeBg);
    }
    if (s.contains('relight') || s.contains('إضاءة') || s.contains('light')) {
      final style = s.contains('warm')
          ? 'warm'
          : s.contains('cool')
              ? 'cool'
              : s.contains('natural')
                  ? 'natural'
                  : s.contains('dramatic')
                      ? 'dramatic'
                      : 'studio';
      return EditRequest(op: EditOp.relight, params: {'style': style});
    }
    // The intent people actually type is "the colour is wrong", not "colourise".
    // A seller under a warm bulb says the shirt looks yellow or that the photo
    // needs its colour fixed; nobody asks for a sepia ramp. The old branch
    // matched on 'colorize'/'color' and produced a sepia image, which is the
    // opposite of the correction being asked for.
    if (s.contains('white balance') ||
        s.contains('توازن') ||
        s.contains('اللون') ||
        s.contains('لون') ||
        s.contains('yellow') ||
        s.contains('أصفر') ||
        s.contains('warm') ||
        s.contains('colour cast') ||
        s.contains('color cast')) {
      return const EditRequest(op: EditOp.autoWhiteBalance);
    }
    if (s.contains('enhance') ||
        s.contains('upscale') ||
        s.contains('تحسين') ||
        s.contains('دقة')) {
      return const EditRequest(op: EditOp.enhance);
    }
    if (s.contains('shadow') || s.contains('ظل')) {
      return const EditRequest(op: EditOp.shadow);
    }
    if (s.contains('amazon') || s.contains('etsy') || s.contains('فحص')) {
      return const EditRequest(op: EditOp.export);
    }
    return EditRequest(op: EditOp.conversational, prompt: t);
  }

  Future<EditResult> _dispatch(EditRequest req) async {
    final path = state.imagePath!;
    switch (req.op) {
      case EditOp.removeBg:
        return _border.removeBg(path);
      case EditOp.enhance:
        // One intent, one result. The chat used to call UpscaleService(factor:4)
        // while AiService.apply used BasicEnhanceService, so "enhance" meant two
        // different operations depending on which screen you tapped it from.
        return _ai.apply(path, EditOp.enhance);
      case EditOp.shadow:
        return _lighting.shadow(path,
            type: req.params['type'] as String? ?? 'natural');
      case EditOp.relight:
        return _lighting.relight(path,
            style: req.params['style'] as String? ?? 'studio');
      case EditOp.autoWhiteBalance:
        return _ai.apply(path, EditOp.autoWhiteBalance);
      case EditOp.export:
        // Same ExportService AiService uses (exportImage), so both paths
        // flatten onto white rather than one of them emitting black-backed
        // JPEGs from transparent cut-outs.
        final f = await _export.exportImage(path, format: 'jpg', quality: 92);
        return f;
      case EditOp.inpaint:
        final maskPath = req.params['maskPath'] as String?;
        if (maskPath == null || maskPath.isEmpty) {
          return const EditResult.failure('A real mask is required');
        }
        return _seika.inpaint(path, maskPath);
      case EditOp.conversational:
      case EditOp.recipe:
        return const EditResult.failure(
          'Conversational editing is not available offline. Use the local editor tools instead.',
        );
      case EditOp.batch:
        return EditResult.failure('Batch processing not supported here');
      case EditOp.portraitBlur:
        // Routed through AiService so the chat cannot drift into a second
        // blur implementation; the depth engine is the only one there is.
        return _ai.apply(
          path,
          EditOp.portraitBlur,
          params: req.params,
        );
      // The remaining pixel operations all go through AiService for the same
      // reason: one dispatcher, one implementation of each operation.
      case EditOp.deblur:
      case EditOp.lowLight:
      case EditOp.upscaleFaithful:
      case EditOp.upscaleCrisp:
      case EditOp.readLabel:
      case EditOp.removeText:
      case EditOp.searchableExport:
      case EditOp.autoStraighten:
      case EditOp.perspectiveFix:
      case EditOp.qualityCheck:
      case EditOp.autoFrame:
      case EditOp.faceBrighten:
      case EditOp.portraitCutout:
      case EditOp.beautyLight:
      case EditOp.tapToSelect:
      case EditOp.replaceBg:
      case EditOp.publish:
      case EditOp.extendCanvas:
        return _ai.apply(path, req.op, params: req.params);
    }
  }

  @override
  void dispose() {
    _stt.stop();
    super.dispose();
  }
}

final chatProvider =
    StateNotifierProvider<ChatController, ChatState>((_) => ChatController());
