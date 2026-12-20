import 'package:equatable/equatable.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_state.dart';

/// What the settings panel shows, read from the workspace (unsaved edits included).
class SettingsState extends Equatable {
  /// Minutes to change lines (`data.transfer`).
  final double transfer;

  const SettingsState({required this.transfer});

  factory SettingsState.defaultObj() => const SettingsState(transfer: 0);

  factory SettingsState.of(WorkspaceState workspace) => SettingsState(transfer: workspace.data.transfer);

  @override
  List<Object?> get props => [transfer];
}
