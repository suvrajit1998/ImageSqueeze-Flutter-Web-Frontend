import 'package:flutter/material.dart';
import '../services/api_service.dart';

enum CompressionStatus { idle, uploading, done, error }

class CompressionResult {
  final String id;
  final String originalFilename;
  final int originalSize;
  final int compressedSize;
  final double savingsPercent;
  final String compressedUrl;
  final String format;
  final int? width;
  final int? height;
  final DateTime createdAt;

  CompressionResult({
    required this.id,
    required this.originalFilename,
    required this.originalSize,
    required this.compressedSize,
    required this.savingsPercent,
    required this.compressedUrl,
    required this.format,
    this.width,
    this.height,
    required this.createdAt,
  });

  int get savedBytes => originalSize - compressedSize;

  factory CompressionResult.fromJson(Map<String, dynamic> json) =>
      CompressionResult(
        id: json['id'] ?? '',
        originalFilename: json['original_filename'] ?? 'Unknown',
        originalSize: json['original_size'] ?? 0,
        compressedSize: json['compressed_size'] ?? 0,
        savingsPercent: (json['savings_percent'] as num).toDouble(),
        compressedUrl: json['compressed_url'] ?? '',
        format: json['format'] ?? 'unknown',
        width: json['width'],
        height: json['height'],
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'])
            : DateTime.now(),
      );
}

class CompressionProvider extends ChangeNotifier {
  CompressionStatus _status = CompressionStatus.idle;
  CompressionResult? _lastResult;
  String? _error;
  double _uploadProgress = 0;
  int _quality = 80;
  String _outputFormat = 'auto';

  // History
  List<CompressionResult> _history = [];
  Map<String, dynamic>? _stats;
  bool _historyLoading = false;

  CompressionStatus get status => _status;
  CompressionResult? get lastResult => _lastResult;
  String? get error => _error;
  double get uploadProgress => _uploadProgress;
  int get quality => _quality;
  String get outputFormat => _outputFormat;
  List<CompressionResult> get history => _history;
  Map<String, dynamic>? get stats => _stats;
  bool get historyLoading => _historyLoading;

  void setQuality(int value) {
    _quality = value;
    notifyListeners();
  }

  void setOutputFormat(String format) {
    _outputFormat = format;
    notifyListeners();
  }

  Future<bool> compress({
    required String fileName,
    required List<int> fileBytes,
  }) async {
    _status = CompressionStatus.uploading;
    _error = null;
    _uploadProgress = 0;
    _lastResult = null;
    notifyListeners();

    try {
      final result = await ApiService().compressImage(
        filePath: '',
        fileName: fileName,
        fileBytes: fileBytes,
        quality: _quality,
        outputFormat: _outputFormat,
        onSendProgress: (sent, total) {
          _uploadProgress = sent / total;
          notifyListeners();
        },
      );
      _lastResult = CompressionResult.fromJson(result);
      _status = CompressionStatus.done;
      notifyListeners();
      return true;
    } on Exception catch (e) {
      _error = e.toString().contains('413')
          ? 'File too large. Max 10 MB allowed.'
          : 'Compression failed. Please try again.';
      _status = CompressionStatus.error;
      notifyListeners();
      return false;
    }
  }

  void reset() {
    _status = CompressionStatus.idle;
    _lastResult = null;
    _error = null;
    _uploadProgress = 0;
    notifyListeners();
  }

  Future<void> loadHistory({int page = 1}) async {
    _historyLoading = true;
    notifyListeners();
    try {
      final res = await ApiService().getHistory(page: page);
      _history = (res['items'] as List)
          .map((e) => CompressionResult.fromJson(e))
          .toList();
    } catch (_) {}
    _historyLoading = false;
    notifyListeners();
  }

  Future<void> loadStats() async {
    try {
      _stats = await ApiService().getStats();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> deleteRecord(String id) async {
    try {
      await ApiService().deleteRecord(id);
      _history.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (_) {}
  }
}
