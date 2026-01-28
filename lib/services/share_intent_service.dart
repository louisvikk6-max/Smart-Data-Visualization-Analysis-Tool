import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import '../presentation/providers/file_providers.dart';

final shareIntentServiceProvider = Provider<ShareIntentService>((ref) {
  return ShareIntentService(ref);
});

/// Service to handle files shared from other apps (WeChat, QQ, etc.)
class ShareIntentService {
  final Ref _ref;
  StreamSubscription? _intentDataStreamSubscription;

  ShareIntentService(this._ref);

  /// Supported file extensions
  static const supportedExtensions = ['xlsx', 'xls', 'csv', 'json'];

  /// Initialize the share intent listener
  void initialize() {
    // Listen for files shared while app is running
    _intentDataStreamSubscription = ReceiveSharingIntent.instance
        .getMediaStream()
        .listen(_handleSharedFiles, onError: _handleError);

    // Handle files shared when app was not running (cold start)
    ReceiveSharingIntent.instance
        .getInitialMedia()
        .then(_handleSharedFiles)
        .catchError(_handleError);
  }

  /// Handle received shared files
  void _handleSharedFiles(List<SharedMediaFile> files) {
    if (files.isEmpty) return;

    for (final file in files) {
      final path = file.path;
      final extension = path.split('.').last.toLowerCase();

      // Validate file type
      if (_isSupportedFileType(extension)) {
        _ref.read(receivedFilesProvider.notifier).addFile(
          ReceivedFile(
            path: path,
            name: path.split('/').last.split('\\').last,
            extension: extension,
            mimeType: file.mimeType ?? _getMimeType(extension),
            receivedAt: DateTime.now(),
          ),
        );

        debugPrint('Received file: $path');
      } else {
        debugPrint('Unsupported file type: $extension');
      }
    }

    // Clear the processed intent
    ReceiveSharingIntent.instance.reset();
  }

  /// Check if file type is supported
  bool _isSupportedFileType(String extension) {
    return supportedExtensions.contains(extension.toLowerCase());
  }

  /// Get MIME type for extension
  String _getMimeType(String extension) {
    switch (extension.toLowerCase()) {
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'xls':
        return 'application/vnd.ms-excel';
      case 'csv':
        return 'text/csv';
      case 'json':
        return 'application/json';
      default:
        return 'application/octet-stream';
    }
  }

  /// Handle errors
  void _handleError(dynamic error) {
    debugPrint('Share intent error: $error');
  }

  /// Dispose the service
  void dispose() {
    _intentDataStreamSubscription?.cancel();
  }
}
