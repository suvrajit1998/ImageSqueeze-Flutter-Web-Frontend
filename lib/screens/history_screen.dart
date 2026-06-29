import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/compression_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CompressionProvider>().loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cp = context.watch<CompressionProvider>();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Compression history',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text('All your compressed images',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          if (cp.historyLoading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(color: AppColors.violet),
              ),
            )
          else if (cp.history.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(Icons.history,
                          color: AppColors.textMuted, size: 32),
                    ),
                    const SizedBox(height: 16),
                    Text('No images compressed yet',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text('Go compress something!',
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                itemCount: cp.history.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _HistoryCard(record: cp.history[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final CompressionResult record;
  const _HistoryCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final cp = context.read<CompressionProvider>();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Row(
        children: [
          // Format badge
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.violetDim,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                record.format.toUpperCase(),
                style: const TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  color: AppColors.violetLight,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.originalFilename,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: AppColors.textPrimary),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      _fmt(record.originalSize),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Text(' → ',
                        style: TextStyle(
                            color: AppColors.textMuted, fontSize: 12)),
                    Text(
                      _fmt(record.compressedSize),
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.success),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Savings pill
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.successDim,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '-${record.savingsPercent.toStringAsFixed(1)}%',
              style: const TextStyle(
                fontFamily: 'SpaceGrotesk',
                color: AppColors.success,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Delete
          IconButton(
            icon: const Icon(Icons.delete_outline,
                color: AppColors.textMuted, size: 18),
            onPressed: () => _confirmDelete(context, cp),
            tooltip: 'Delete',
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, CompressionProvider cp) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.surfaceBorder)),
        title: const Text('Delete record'),
        content: const Text(
            'This will remove the record and delete the image from Cloudinary.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok == true) await cp.deleteRecord(record.id);
  }

  String _fmt(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
