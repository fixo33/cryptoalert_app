/// Analysis status enum matching backend AnalysisStatus enum
/// Backend enum: PENDING, IN_PROGRESS, COMPLETED, FAILED
enum AnalysisStatus {
  pending,
  inProgress,
  completed,
  failed,
}

extension AnalysisStatusExtension on AnalysisStatus {
  String get value {
    switch (this) {
      case AnalysisStatus.pending:
        return 'pending';
      case AnalysisStatus.inProgress:
        return 'in_progress';
      case AnalysisStatus.completed:
        return 'completed';
      case AnalysisStatus.failed:
        return 'failed';
    }
  }

  String get displayName {
    switch (this) {
      case AnalysisStatus.pending:
        return 'Pending';
      case AnalysisStatus.inProgress:
        return 'In Progress';
      case AnalysisStatus.completed:
        return 'Completed';
      case AnalysisStatus.failed:
        return 'Failed';
    }
  }

  static AnalysisStatus fromString(String status) {
    // Normalize string: lowercase and remove underscores/hyphens
    final normalized = status.toLowerCase().replaceAll('_', '').replaceAll('-', '');

    switch (normalized) {
      case 'pending':
        return AnalysisStatus.pending;
      case 'inprogress':
        return AnalysisStatus.inProgress;
      case 'completed':
        return AnalysisStatus.completed;
      case 'failed':
        return AnalysisStatus.failed;
      default:
        // Fallback to pending for unknown statuses
        return AnalysisStatus.pending;
    }
  }
}