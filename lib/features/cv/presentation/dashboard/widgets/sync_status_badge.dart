import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../bloc/cv_cubit.dart';
import '../../../data/cv_repository.dart';

/// Small pill in the dashboard header telling the owner whether their
/// edits have reached the cloud. Errors also get a snackbar so they are
/// not missed while scrolled down in a long editor.
class SyncStatusBadge extends StatefulWidget {
  const SyncStatusBadge({super.key});

  @override
  State<SyncStatusBadge> createState() => _SyncStatusBadgeState();
}

class _SyncStatusBadgeState extends State<SyncStatusBadge> {
  String? _lastShownError;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ValueListenableBuilder<CvSyncState>(
      valueListenable: context.read<CvCubit>().syncState,
      builder: (context, sync, _) {
        if (sync.status == CvSyncStatus.error &&
            sync.message != _lastShownError) {
          _lastShownError = sync.message;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(sync.message ?? 'Publish failed.')),
            );
          });
        }
        final (label, icon, color) = switch (sync.status) {
          CvSyncStatus.synced => ('PUBLISHED', Icons.cloud_done_outlined, palette.accent),
          CvSyncStatus.saving => ('PUBLISHING…', Icons.cloud_upload_outlined, palette.inkDim),
          CvSyncStatus.error => ('PUBLISH FAILED', Icons.cloud_off_outlined, palette.signal),
          CvSyncStatus.localOnly => ('THIS DEVICE ONLY', Icons.devices_outlined, palette.inkDim),
        };
        return Tooltip(
          message: sync.message ?? _tooltipFor(sync.status),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 6),
              Text(label, style: CvText.mono(context, color: color)),
            ],
          ),
        );
      },
    );
  }

  static String _tooltipFor(CvSyncStatus status) => switch (status) {
        CvSyncStatus.synced => 'Visitors see the latest version.',
        CvSyncStatus.saving => 'Uploading your latest edit.',
        CvSyncStatus.error => 'The last upload failed.',
        CvSyncStatus.localOnly =>
          'Edits are stored in this browser only. Sign in to publish.',
      };
}
