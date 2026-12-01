import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../auth/models/app_user.dart';
import '../data/report_repository.dart';
import '../models/facility_report.dart';

/// Session-scoped report stream, filters, counts, and mutations (Owner: Member 3).
class ReportProvider extends ChangeNotifier {
  ReportProvider({required ReportRepository repository})
    : _repository = repository;

  final ReportRepository _repository;
  StreamSubscription<List<FacilityReport>>? _subscription;
  StreamSubscription<List<FacilityReport>>? _campusSubscription;

  String? _activeUid;
  UserRole? _activeRole;
  int _sessionGeneration = 0;

  List<FacilityReport> _reports = const [];
  List<FacilityReport> _campusReports = const [];
  bool _isLoading = false;
  bool _isCampusLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _campusErrorMessage;

  ReportStatus? _statusFilter;
  ReportCategory? _categoryFilter;
  String _searchQuery = '';

  ReportStatus? _campusStatusFilter;
  ReportCategory? _campusCategoryFilter;
  String _campusSearchQuery = '';
  bool _disposed = false;

  List<FacilityReport> get allReports => _reports;
  List<FacilityReport> get campusReports => _campusReports;
  bool get isLoading => _isLoading;
  bool get isCampusLoading => _isCampusLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get campusErrorMessage => _campusErrorMessage;
  ReportStatus? get statusFilter => _statusFilter;
  ReportCategory? get categoryFilter => _categoryFilter;
  String get searchQuery => _searchQuery;
  ReportStatus? get campusStatusFilter => _campusStatusFilter;
  ReportCategory? get campusCategoryFilter => _campusCategoryFilter;
  String get campusSearchQuery => _campusSearchQuery;

  int get totalCount => _reports.length;
  int get submittedCount =>
      _reports.where((r) => r.status == ReportStatus.submitted).length;
  int get inProgressCount =>
      _reports.where((r) => r.status == ReportStatus.inProgress).length;
  int get resolvedCount =>
      _reports.where((r) => r.status == ReportStatus.resolved).length;

  List<FacilityReport> get filteredReports => _filterAndSortReports(
    source: _reports,
    status: _statusFilter,
    category: _categoryFilter,
    query: _searchQuery,
    includeReporter: _activeRole == UserRole.admin,
  );

  List<FacilityReport> get filteredCampusReports => _filterAndSortReports(
    source: _campusReports,
    status: _campusStatusFilter,
    category: _campusCategoryFilter,
    query: _campusSearchQuery,
    includeReporter: false,
  );

  List<FacilityReport> _filterAndSortReports({
    required List<FacilityReport> source,
    required ReportStatus? status,
    required ReportCategory? category,
    required String query,
    required bool includeReporter,
  }) {
    final normalized = query.trim().toLowerCase();
    final matched = source.where((report) {
      if (status != null && report.status != status) {
        return false;
      }
      if (category != null && report.category != category) {
        return false;
      }
      if (normalized.isNotEmpty) {
        final matchesTitle = report.title.toLowerCase().contains(normalized);
        final matchesDescription = report.description.toLowerCase().contains(
          normalized,
        );
        final matchesLocation = report.location.toLowerCase().contains(
          normalized,
        );
        final matchesAddress =
            report.address?.toLowerCase().contains(normalized) ?? false;
        final matchesCategory = report.category.label.toLowerCase().contains(
          normalized,
        );
        final matchesReporter =
            includeReporter &&
            (report.reporterName?.toLowerCase().contains(normalized) ?? false);
        if (!matchesTitle &&
            !matchesDescription &&
            !matchesLocation &&
            !matchesAddress &&
            !matchesCategory &&
            !matchesReporter) {
          return false;
        }
      }
      return true;
    }).toList();

    matched.sort((a, b) {
      final aTime = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
    return matched;
  }

  /// Synchronizes active Firestore/mock streams with the authenticated user.
  void syncSession(AppUser? user) {
    if (user == null) {
      _clearSession();
      return;
    }
    if (_activeUid == user.uid && _activeRole == user.role) {
      return;
    }
    _bindStream(user);
  }

  void retryLoad() {
    if (_activeUid == null || _activeRole == null) return;
    _subscribe(_activeUid!, _activeRole!);
  }

  void _bindStream(AppUser user) {
    _activeUid = user.uid;
    _activeRole = user.role;
    _statusFilter = null;
    _categoryFilter = null;
    _searchQuery = '';
    _campusStatusFilter = null;
    _campusCategoryFilter = null;
    _campusSearchQuery = '';
    _subscribe(user.uid, user.role);
  }

  void _subscribe(String uid, UserRole role) {
    _subscription?.cancel();
    _campusSubscription?.cancel();
    final generation = ++_sessionGeneration;
    _reports = const [];
    _campusReports = const [];
    _isLoading = true;
    _isCampusLoading = role != UserRole.admin;
    _errorMessage = null;
    _campusErrorMessage = null;
    notifyListeners();

    final stream = role == UserRole.admin
        ? _repository.watchAllReports()
        : _repository.watchMyReports(uid);

    _subscription = stream.listen(
      (items) {
        if (_disposed || generation != _sessionGeneration) return;
        _reports = items;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        if (_disposed || generation != _sessionGeneration) return;
        _isLoading = false;
        _errorMessage = error is ReportFailure
            ? error.message
            : 'Koneksi bermasalah. Coba lagi.';
        notifyListeners();
      },
    );

    if (role != UserRole.admin) {
      _campusSubscription = _repository.watchCampusReports().listen(
        (items) {
          if (_disposed || generation != _sessionGeneration) return;
          _campusReports = items;
          _isCampusLoading = false;
          _campusErrorMessage = null;
          notifyListeners();
        },
        onError: (Object error) {
          if (_disposed || generation != _sessionGeneration) return;
          _isCampusLoading = false;
          _campusErrorMessage = error is ReportFailure
              ? error.message
              : 'Koneksi bermasalah. Coba lagi.';
          notifyListeners();
        },
      );
    }
  }

  void _clearSession() {
    if (_activeUid == null &&
        _reports.isEmpty &&
        _campusReports.isEmpty &&
        !_isLoading) {
      return;
    }
    _sessionGeneration++;
    _subscription?.cancel();
    _subscription = null;
    _campusSubscription?.cancel();
    _campusSubscription = null;
    _activeUid = null;
    _activeRole = null;
    _reports = const [];
    _campusReports = const [];
    _isLoading = false;
    _isCampusLoading = false;
    _isSubmitting = false;
    _errorMessage = null;
    _campusErrorMessage = null;
    _statusFilter = null;
    _categoryFilter = null;
    _searchQuery = '';
    _campusStatusFilter = null;
    _campusCategoryFilter = null;
    _campusSearchQuery = '';
    notifyListeners();
  }

  void setStatusFilter(ReportStatus? status) {
    if (_statusFilter == status) return;
    _statusFilter = status;
    notifyListeners();
  }

  void setCategoryFilter(ReportCategory? category) {
    if (_categoryFilter == category) return;
    _categoryFilter = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    _statusFilter = null;
    _categoryFilter = null;
    _searchQuery = '';
    notifyListeners();
  }

  void setCampusStatusFilter(ReportStatus? status) {
    if (_campusStatusFilter == status) return;
    _campusStatusFilter = status;
    notifyListeners();
  }

  void setCampusCategoryFilter(ReportCategory? category) {
    if (_campusCategoryFilter == category) return;
    _campusCategoryFilter = category;
    notifyListeners();
  }

  void setCampusSearchQuery(String query) {
    if (_campusSearchQuery == query) return;
    _campusSearchQuery = query;
    notifyListeners();
  }

  void clearCampusFilters() {
    _campusStatusFilter = null;
    _campusCategoryFilter = null;
    _campusSearchQuery = '';
    notifyListeners();
  }

  FacilityReport? findById(String reportId) {
    for (final report in _reports) {
      if (report.id == reportId) return report;
    }
    for (final report in _campusReports) {
      if (report.id == reportId) return report;
    }
    return null;
  }

  Future<String?> createReport(ReportDraft draft) async {
    if (_isSubmitting) return null;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      return await _repository.createReport(draft);
    } on ReportFailure catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'Koneksi bermasalah. Coba lagi.';
      return null;
    } finally {
      _isSubmitting = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> updateStatus(
    String reportId,
    ReportStatus status, {
    String? resolutionPhotoBase64,
  }) async {
    if (_isSubmitting) return false;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.updateStatus(
        reportId,
        status,
        resolutionPhotoBase64: resolutionPhotoBase64,
      );
      return true;
    } on ReportFailure catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Koneksi bermasalah. Coba lagi.';
      return false;
    } finally {
      _isSubmitting = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    _campusSubscription?.cancel();
    super.dispose();
  }
}
