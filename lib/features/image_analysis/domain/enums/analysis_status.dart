enum AnalysisStatus {
  pending,
  processing,
  completed,
  failed,
  cancelled,
}

extension AnalysisStatusExtension on AnalysisStatus {
  String get value {
    switch (this) {
      case AnalysisStatus.pending:
        return 'PENDING';
      case AnalysisStatus.processing:
        return 'PROCESSING';
      case AnalysisStatus.completed:
        return 'COMPLETED';
      case AnalysisStatus.failed:
        return 'FAILED';
      case AnalysisStatus.cancelled:
        return 'CANCELLED';
    }
  }

  String get displayName {
    switch (this) {
      case AnalysisStatus.pending:
        return 'Pending';
      case AnalysisStatus.processing:
        return 'Processing';
      case AnalysisStatus.completed:
        return 'Completed';
      case AnalysisStatus.failed:
        return 'Failed';
      case AnalysisStatus.cancelled:
        return 'Cancelled';
    }
  }

  static AnalysisStatus fromString(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return AnalysisStatus.pending;
      case 'PROCESSING':
        return AnalysisStatus.processing;
      case 'COMPLETED':
        return AnalysisStatus.completed;
      case 'FAILED':
        return AnalysisStatus.failed;
      case 'CANCELLED':
        return AnalysisStatus.cancelled;
      default:
        return AnalysisStatus.pending;
    }
  }
}