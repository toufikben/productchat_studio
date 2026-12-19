import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';

import '../../services/history_service.dart';
import '../../services/operation_gate.dart';
import '../../models/edit_request.dart';

/// Stand-in when a service failed without saying why.
///
/// The editor screen classifies this to the generic sentence. A named token
/// rather than null, because null means "no error" to the screen.
const errFallbackToken = 'ERR_FALLBACK';

class EditorText {
  final String id;
  final String text;
  final Offset position;
  final double fontSize;
  final Color color;
  final bool bold;
  const EditorText(
      {required this.id,
      required this.text,
      this.position = const Offset(40, 40),
      this.fontSize = 28,
      this.color = Colors.white,
      this.bold = true});
  EditorText copyWith(
          {String? text,
          Offset? position,
          double? fontSize,
          Color? color,
          bool? bold}) =>
      EditorText(
          id: id,
          text: text ?? this.text,
          position: position ?? this.position,
          fontSize: fontSize ?? this.fontSize,
          color: color ?? this.color,
          bold: bold ?? this.bold);
}

class EditorState {
  final String? imagePath, originalPath, error;
  final List<String> history;
  final int historyIndex;
  final List<EditorText> texts;
  final int? selectedTextIndex;
  final bool showLayers, showBefore, busy;

  /// The text read from the photo, when the user asked what the label says.
  ///
  /// Held on the state rather than returned, because the editor is the surface
  /// that shows it and the operation is asynchronous: a returned value would
  /// have to be awaited by the widget that tapped the button, and that widget
  /// is a stateless toolbar item.
  final String? readText;

  const EditorState(
      {this.imagePath,
      this.originalPath,
      this.history = const [],
      this.historyIndex = -1,
      this.texts = const [],
      this.selectedTextIndex,
      this.showLayers = false,
      this.showBefore = false,
      this.busy = false,
      this.readText,
      this.error});
  bool get canUndo => historyIndex > 0;
  bool get canRedo => historyIndex >= 0 && historyIndex < history.length - 1;
  EditorState copyWith(
          {String? imagePath,
          String? originalPath,
          String? error,
          List<String>? history,
          int? historyIndex,
          List<EditorText>? texts,
          int? selectedTextIndex,
          bool clearSelection = false,
          bool? showLayers,
          bool? showBefore,
          bool? busy,
          String? readText,
          bool clearReadText = false,
          bool clearError = false}) =>
      EditorState(
          imagePath: imagePath ?? this.imagePath,
          originalPath: originalPath ?? this.originalPath,
          // Carried forward, not dropped.
          //
          // This used to be `error: error`, which meant *every* copyWith
          // erased the error along with the fields it was not given. `_apply`
          // sets the failure message and then clears `busy` in its `finally`,
          // so the message was gone before the frame that would have drawn it.
          // Every failed operation on a released build therefore looked like a
          // button that did nothing: spinner, then silence. Measured on the
          // phone Dec 2026 for Remove BG, Shadow and Enhance.
          //
          // Clearing is now explicit and opt-in ([clearError]), which is what
          // the successful paths and the next attempt want.
          error: clearError ? null : (error ?? this.error),
          history: history ?? this.history,
          historyIndex: historyIndex ?? this.historyIndex,
          texts: texts ?? this.texts,
          selectedTextIndex: clearSelection
              ? null
              : (selectedTextIndex ?? this.selectedTextIndex),
          showLayers: showLayers ?? this.showLayers,
          showBefore: showBefore ?? this.showBefore,
          busy: busy ?? this.busy,
          readText: clearReadText ? null : (readText ?? this.readText));
}

class EditorController extends StateNotifier<EditorState> {
  EditorController() : super(const EditorState());
  final _gate = OperationGate();
  void loadImage(String path) => state = state.copyWith(
      imagePath: path, originalPath: path, history: [path], historyIndex: 0);
  Future<void> _apply(EditOp op,
      {Map<String, dynamic> params = const {}}) async {
    final path = state.imagePath;
    if (path == null) return;

    // Gate, run, and charge all happen in one place now. The editor used to
    // own its own copy of that logic, which disagreed with the chat's copy on
    // both the currency and the eligibility rule; see [OperationGate].
    final block = _gate.blockReason(op);
    if (block != null) {
      state = state.copyWith(error: block);
      return;
    }

    state = state.copyWith(busy: true, clearError: true);
    try {
      final result = await _gate.run(path, op, params: params);
      if (result.ok && result.outputPath != null) {
        await _push(result.outputPath!, op.name);
      } else {
        // The raw string, not a sentence: this controller has no BuildContext,
        // so it cannot translate. The editor screen classifies and words it.
        state = state.copyWith(error: result.error ?? errFallbackToken);
      }
    } catch (e) {
      // A throw used to leave the editor silent: `finally` cleared `busy` and
      // the exception went to the zone handler, which on a release build is not
      // wired to any surface. Whatever the gate did not catch, the user is
      // told about here.
      //
      // `e.toString()` is the raw text, not a sentence, for the same reason as
      // above: the screen classifies it. classifyError passes unknown text
      // through untouched, so nothing here needs wording.
      state = state.copyWith(error: 'ERR_EXCEPTION: $e');
    } finally {
      if (mounted) state = state.copyWith(busy: false);
    }
  }

  Future<void> _push(String path, String operation) async {
    final items = [...state.history.take(state.historyIndex + 1), path];
    state = state.copyWith(
        imagePath: path, history: items, historyIndex: items.length - 1);
    await historyService.record(path: path, operation: operation);
  }

  Future<void> removeBg() => _apply(EditOp.removeBg);
  Future<void> addShadow() => _apply(EditOp.shadow);
  Future<void> enhance() => _apply(EditOp.enhance);
  Future<void> relight() => _apply(EditOp.relight);
  Future<void> portraitBlur() =>
      _apply(EditOp.portraitBlur, params: const {'strength': 18});
  Future<void> deblur() => _apply(EditOp.deblur);
  Future<void> lowLight() => _apply(EditOp.lowLight);

  /// Levels the photo against the straight lines in it.
  Future<void> autoStraighten() => _apply(EditOp.autoStraighten);

  /// Warps the detected quadrilateral onto a rectangle.
  ///
  /// `aspectRatio` is left unset: the engine derives the shape from the
  /// measured corners, which is the object's own proportion. Forcing a fixed
  /// ratio would stretch every product that is not that shape.
  Future<void> perspectiveFix() => _apply(EditOp.perspectiveFix);

  /// Scores the photo and writes the verdict into an annotated copy.
  ///
  /// Through [_apply] because the result is a picture, not text: the engine
  /// writes the scores into a copy's PNG text chunks so the verdict travels
  /// with the file, and that belongs on the undo stack like any other result.
  Future<void> qualityCheck() => _apply(EditOp.qualityCheck);

  /// Corrects the colour cast the room's lighting left on the product.
  ///
  /// Through [_apply] because the result is a picture, not a report.
  Future<void> autoWhiteBalance() => _apply(EditOp.autoWhiteBalance);

  /// Crops around where a buyer would look.
  ///
  /// The square default is what marketplace grids ask for; the share of 0.8
  /// keeps some breathing room around the subject instead of cropping to its
  /// bounding box, which reads as cramped on a listing.
  Future<void> autoFrame() => _apply(
        EditOp.autoFrame,
        params: const {'attentionShare': 0.80, 'targetAspect': 1.0},
      );

  /// Lifts the shadows on a face without touching the background.
  ///
  /// A separate button from Enhance because they answer different problems: a
  /// seller modelling the item is lit from above, so the forehead is correct and
  /// the eyes are not. Enhancing the whole frame blows out the background before
  /// the face comes up.
  Future<void> faceBrighten() => _apply(
        EditOp.faceBrighten,
        params: const {'amount': 0.35},
      );

  /// Cuts the person out of the frame, keeping only what the multiclass
  /// segmenter calls them: hair, both skin classes, clothes and accessories.
  ///
  /// A different product from [removeBg] and named differently for that reason.
  /// `removeBg` promises a product with a clean alpha edge and uses the matting
  /// model; this promises a *person*, which needs the model that knows which
  /// pixels are hair. On a photo of a person the two disagree, and on a photo of
  /// a product this one finds nothing - which is why neither is offered as a
  /// fallback for the other.
  Future<void> portraitCutout() => _apply(EditOp.portraitCutout);

  /// Opens the shadows on a face and on the hair, weighted by how much of each
  /// pixel belongs to them.
  Future<void> beautyLight() => _apply(
        EditOp.beautyLight,
        params: const {'maxGain': 0.45},
      );

  /// Reads the text in the photo and shows it to the user.
  ///
  /// Handled here rather than through [_apply] because the result is a text
  /// file, not a picture: there is nothing to push onto the undo stack, and the
  /// editor must not replace the image being edited with a `.txt`.
  Future<void> readLabel() async {
    final path = state.imagePath;
    if (path == null) return;

    final block = _gate.blockReason(EditOp.readLabel);
    if (block != null) {
      state = state.copyWith(error: block);
      return;
    }

    state = state.copyWith(busy: true, clearError: true);
    try {
      final result = await _gate.run(path, EditOp.readLabel);
      if (!result.ok || result.outputPath == null) {
        // Raw again: see the note on _apply's error.
        state = state.copyWith(error: result.error ?? errFallbackToken);
        return;
      }
      // The text itself, not the path: the user asked what the label says, and
      // a file path is not an answer. The file is still written and can be
      // shared from the history screen.
      state = state.copyWith(
        readText: await File(result.outputPath!).readAsString(),
      );
    } catch (e) {
      state = state.copyWith(error: 'ERR_EXCEPTION: $e');
    } finally {
      if (mounted) state = state.copyWith(busy: false);
    }
  }

  Future<void> upscaleFaithful() => _apply(EditOp.upscaleFaithful);
  Future<void> upscaleCrisp() => _apply(EditOp.upscaleCrisp);

  /// Erases the text the OCR pass finds, inpainting behind it.
  ///
  /// Split from [removeText], which deletes a text *layer* the seller added.
  /// Two unrelated operations sharing a name is how a toolbar button ends up
  /// calling the wrong one - which is exactly why this is named for what it
  /// removes rather than for the method it forwards to.
  Future<void> erasePhotoText() => _apply(EditOp.removeText);

  /// Writes the photo's text into the PNG so it is searchable.
  Future<void> exportSearchable() => _apply(EditOp.searchableExport);
  void undo() {
    if (state.canUndo) {
      state = state.copyWith(
          imagePath: state.history[state.historyIndex - 1],
          historyIndex: state.historyIndex - 1);
    }
  }

  void redo() {
    if (state.canRedo) {
      state = state.copyWith(
          imagePath: state.history[state.historyIndex + 1],
          historyIndex: state.historyIndex + 1);
    }
  }

  void reset() {
    if (state.originalPath != null) loadImage(state.originalPath!);
  }

  void addText() {
    final list = [
      ...state.texts,
      EditorText(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          text: 'Your text')
    ];
    state = state.copyWith(texts: list, selectedTextIndex: list.length - 1);
  }

  void moveText(int index, Offset delta) {
    if (index < 0 || index >= state.texts.length) return;
    final list = [...state.texts];
    list[index] = list[index].copyWith(position: list[index].position + delta);
    state = state.copyWith(texts: list);
  }

  void selectText(int index) =>
      state = state.copyWith(selectedTextIndex: index);
  void updateText(int index, String text) {
    final list = [...state.texts];
    if (index >= 0 && index < list.length) {
      list[index] = list[index].copyWith(text: text);
      state = state.copyWith(texts: list);
    }
  }

  void removeText(int index) {
    final list = [...state.texts]..removeAt(index);
    state = state.copyWith(texts: list, clearSelection: true);
  }

  void toggleBefore() => state = state.copyWith(showBefore: !state.showBefore);
  void toggleLayers() => state = state.copyWith(showLayers: !state.showLayers);

  void pickBackground() {
    // TODO(phase-3): open the background library picker.
    // Navigating to a background picker screen requires a BuildContext;
    // callers should use the router directly: context.push('/backgrounds').
    // This stub is intentionally left unimplemented until the backgrounds
    // feature is scoped and the route exists.
  }

  /// Navigates to the Compliance review screen.
  ///
  /// Requires a [BuildContext] so the stub is wired here as a no-op;
  /// call [_navigateToCompliance] from the UI layer with the correct context.
  void checkCompliance() {
    // Intentionally not implemented in the controller: navigation requires a
    // BuildContext that StateNotifier does not have. The editor screen should
    // call `context.push('/compliance')` directly when this button is tapped.
    // See EditorScreen for the correct call site.
  }

  /// Called from the UI layer to navigate to the Compliance screen.
  void navigateToCompliance(BuildContext context) {
    context.push('/compliance');
  }
}

final editorProvider = StateNotifierProvider<EditorController, EditorState>(
    (_) => EditorController());
