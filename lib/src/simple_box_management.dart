import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:simple_box/src/simple_box_state.dart';

/// A lightweight state management container that broadcasts state changes
/// to its subscribed [SimpleBoxWidget] instances.
///
/// Extend [SimpleBox] to manage and distribute state updates throughout
/// your widget tree.
///
/// The generic type [T] must extend [SimpleBoxState].
///
/// Example:
/// ```dart
/// class CounterBox extends SimpleBox<CounterState> {
///   void increment() {
///     updateState(CounterState());
///   }
/// }
/// ```
class SimpleBox<T extends SimpleBoxState> {
  final StreamController<T> _streamController =
  StreamController<T>.broadcast();

  int _referenceCount = 0;
  bool _isDisposed = false;

  /// Returns the current number of widgets referencing this box.
  ///
  /// This property is primarily intended for testing purposes.
  @visibleForTesting
  int get referenceCount => _referenceCount;

  /// Indicates whether this box has been disposed.
  ///
  /// This property is primarily intended for testing purposes.
  @visibleForTesting
  bool get isDisposed => _isDisposed;

  /// Increases the number of active references to this box.
  ///
  /// This method is primarily exposed for testing purposes.
  @visibleForTesting
  void addReference() => _addReference();

  /// Decreases the number of active references to this box.
  ///
  /// This method is primarily exposed for testing purposes.
  @visibleForTesting
  void removeReference() => _removeReference();

  /// Publishes a new state to all subscribed widgets.
  ///
  /// The state is emitted only while this box is active.
  ///
  /// Subclasses should call this method whenever the managed state changes.
  ///
  /// The [state] parameter represents the new state to broadcast.
  @protected
  void updateState(T state) {
    if (!_isDisposed) {
      try {
        _streamController.sink.add(state);
      } catch (e) {
        debugPrint('Error updating state: $e');
      }
    }
  }

  /// Internal stream used by [SimpleBoxWidget] to listen for state changes.
  Stream<T> get _stream => _streamController.stream;

  /// Registers a new reference to this box.
  void _addReference() {
    _referenceCount++;
  }

  /// Removes a reference and disposes the box when no references remain.
  void _removeReference() {
    _referenceCount--;
    if (_referenceCount <= 0) {
      _dispose();
    }
  }

  /// Closes the state stream and marks this box as disposed.
  ///
  /// This operation is performed only once.
  void _dispose() {
    if (!_isDisposed) {
      _isDisposed = true;
      _streamController.close();
    }
  }
}

/// A widget that listens to state changes from a [SimpleBox].
///
/// Rebuilds its UI whenever a new state is emitted by the associated
/// [SimpleBox].
///
/// Optionally, a [listener] callback can be provided to perform side effects
/// whenever the widget builds with a state.
///
/// The generic type [T] must extend [SimpleBoxState].
class SimpleBoxWidget<T extends SimpleBoxState> extends StatefulWidget {
  /// Creates a widget that listens to the provided [simpleBox].
  ///
  /// The [builder] callback is required to build the UI based on the current
  /// state.
  ///
  /// The [simpleBox] parameter specifies the state management container.
  ///
  /// The optional [listener] callback is invoked with the current state
  /// whenever the widget builds.
  const SimpleBoxWidget({
    super.key,
    required this.builder,
    this.listener,
    required this.simpleBox,
  });

  /// Builds the widget UI using the current state.
  ///
  /// Receives the latest state of type [T].
  final Widget Function(T) builder;

  /// An optional callback invoked with the current state whenever the widget
  /// builds.
  ///
  /// Useful for handling side effects outside the widget-building process.
  final void Function(T)? listener;

  /// The state management container observed by this widget.
  final SimpleBox<T> simpleBox;

  @override
  State<SimpleBoxWidget<T>> createState() => _SimpleBoxWidgetState<T>();
}

/// Internal state implementation for [SimpleBoxWidget].
///
/// Manages the subscription lifecycle by registering and removing references
/// to the associated [SimpleBox].
class _SimpleBoxWidgetState<T extends SimpleBoxState>
    extends State<SimpleBoxWidget<T>> {
  @override
  void initState() {
    super.initState();
    widget.simpleBox._addReference();
  }

  @override
  void dispose() {
    widget.simpleBox._removeReference();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<T>(
      stream: widget.simpleBox._stream,
      builder: (_, snapshot) {
        // Create the state only once.
        final T state = snapshot.data ?? InitialState() as T;

        if (widget.listener != null) {
          widget.listener!(state);
        }

        return widget.builder(state);
      },
    );
  }
}
