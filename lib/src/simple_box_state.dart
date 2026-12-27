
/// Base class for all states managed by [SimpleBox].
///
/// Extend this class to define custom states for your application.
///
/// The package provides several commonly used states, including
/// [InitialState], [LoadingState], [ErrorState], and [SuccessState].
class SimpleBoxState {}

/// Represents the initial state of a screen.
///
/// This state is typically used before any operation has started.
final class InitialState extends SimpleBoxState {}

/// Represents a request to rebuild the screen.
///
/// Emit this state when the UI needs to rebuild without providing
/// additional state data.
final class RebuildScreenState extends SimpleBoxState {}

/// Represents a loading state.
///
/// Use this state to indicate that an asynchronous operation is in progress.
final class LoadingState extends SimpleBoxState {}

/// Represents an error state.
///
/// Can optionally contain an error [message] describing what went wrong.
final class ErrorState extends SimpleBoxState {
  /// Creates an error state with an optional [message].
  ErrorState({this.message});

  /// An optional description of the error.
  final String? message;
}

/// Represents a successful operation.
///
/// Can optionally contain [data] returned by the completed operation.
final class SuccessState extends SimpleBoxState {
  /// Creates a success state with optional result [data].
  SuccessState({this.data});

  /// The optional data returned by the successful operation.
  final dynamic data;
}

/// Represents a loading dialog state.
///
/// Use this state to indicate that a loading dialog should be displayed.
final class LoadingDialogState extends SimpleBoxState {}

/// Represents an error dialog state.
///
/// Can optionally contain an error [message] to display in the dialog.
final class ErrorDialogState extends SimpleBoxState {
  /// Creates an error dialog state with an optional [message].
  ErrorDialogState({this.message});

  /// The optional error message displayed in the dialog.
  final String? message;
}

/// Represents a successful operation displayed through a dialog.
///
/// Can optionally contain [data] associated with the successful operation.
final class SuccessDialogState extends SimpleBoxState {
  /// Creates a success dialog state with optional result [data].
  SuccessDialogState({this.data});

  /// The optional data associated with the successful operation.
  final dynamic data;
}
