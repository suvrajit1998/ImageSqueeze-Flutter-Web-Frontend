import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme.dart';
import '../providers/compression_provider.dart';

class UploadWidget extends StatefulWidget {
  const UploadWidget({super.key});
  @override
  State<UploadWidget> createState() => _UploadWidgetState();
}

class _UploadWidgetState extends State<UploadWidget> {
  bool _isDragOver = false;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.bytes == null) return;

    final compression =
        context.read<CompressionProvider>();
    await compression.compress(
      fileName: file.name,
      fileBytes: file.bytes!.toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final compression = context.watch<CompressionProvider>();
    final isUploading =
        compression.status == CompressionStatus.uploading;
    final isDone = compression.status == CompressionStatus.done;

    if (isDone && compression.lastResult != null) {
      return _ResultCard(result: compression.lastResult!);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Drop zone
        GestureDetector(
          onTap: isUploading ? null : _pickFile,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 260,
            decoration: BoxDecoration(
              color: _isDragOver
                  ? AppColors.violetDim
                  : AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isDragOver
                    ? AppColors.violet
                    : AppColors.surfaceBorder,
                width: _isDragOver ? 2 : 1,
              ),
            ),
            child: isUploading
                ? _UploadProgress(progress: compression.uploadProgress)
                : _DropZoneContent(isDragOver: _isDragOver),
          ),
        ),

        const SizedBox(height: 20),

        // Controls
        _CompressionControls(),

        const SizedBox(height: 20),

        // CTA
        ElevatedButton.icon(
          onPressed: isUploading ? null : _pickFile,
          icon: const Icon(Icons.upload_rounded, size: 18),
          label: const Text('Choose image'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),

        if (compression.error != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.danger.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: AppColors.danger.withOpacity(0.3)),
            ),
            child: Row(children: [
              const Icon(Icons.error_outline,
                  color: AppColors.danger, size: 16),
              const SizedBox(width: 8),
              Text(compression.error!,
                  style: const TextStyle(
                      color: AppColors.danger, fontSize: 13)),
            ]),
          ),
        ],
      ],
    );
  }
}

class _DropZoneContent extends StatelessWidget {
  final bool isDragOver;
  const _DropZoneContent({required this.isDragOver});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.violetDim,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.cloud_upload_outlined,
              color: AppColors.violetLight, size: 32),
        ),
        const SizedBox(height: 16),
        Text(
          'Drop your image here',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        Text(
          'JPEG · PNG · WebP · GIF · BMP  ·  Max 10 MB',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _UploadProgress extends StatelessWidget {
  final double progress;
  const _UploadProgress({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 72,
          height: 72,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 5,
                color: AppColors.violet,
                backgroundColor: AppColors.violetDim,
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: const TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Compressing…',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          'Cloudinary is working its magic',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _CompressionControls extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cp = context.watch<CompressionProvider>();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Compression settings',
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: AppColors.textMuted, letterSpacing: 0.5)),
          const SizedBox(height: 16),

          // Quality slider
          Row(
            children: [
              const Icon(Icons.tune, size: 16, color: AppColors.textMuted),
              const SizedBox(width: 8),
              Text('Quality',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.violetDim,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${cp.quality}',
                  style: const TextStyle(
                    fontFamily: 'SpaceGrotesk',
                    color: AppColors.violetLight,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: cp.quality.toDouble(),
            min: 10,
            max: 100,
            divisions: 18,
            activeColor: AppColors.violet,
            inactiveColor: AppColors.violetDim,
            onChanged: (v) => cp.setQuality(v.toInt()),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Smaller file',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontSize: 11)),
              Text('Higher quality',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontSize: 11)),
            ],
          ),

          const SizedBox(height: 16),

          // Format
          Row(
            children: [
              const Icon(Icons.image_outlined, size: 16, color: AppColors.textMuted),
              const SizedBox(width: 8),
              Text('Output format',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['auto', 'webp', 'jpeg', 'png'].map((fmt) {
              final selected = cp.outputFormat == fmt;
              return ChoiceChip(
                label: Text(fmt == 'auto' ? 'Auto (best)' : fmt.toUpperCase()),
                selected: selected,
                onSelected: (_) => cp.setOutputFormat(fmt),
                selectedColor: AppColors.violet,
                backgroundColor: AppColors.surfaceElevated,
                labelStyle: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
                side: BorderSide(
                    color: selected
                        ? AppColors.violet
                        : AppColors.surfaceBorder),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final CompressionResult result;
  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final compression = context.read<CompressionProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Savings hero
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.surfaceBorder),
          ),
          child: Column(
            children: [
              // Circular savings meter
              SizedBox(
                width: 140,
                height: 140,
                child: CustomPaint(
                  painter: _SavingsMeterPainter(
                      savings: result.savingsPercent / 100),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${result.savingsPercent.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontFamily: 'SpaceGrotesk',
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Text(
                          'saved',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                result.originalFilename,
                style: Theme.of(context).textTheme.titleMedium,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),

              // Stats row
              Row(
                children: [
                  _StatCell(
                    label: 'Original',
                    value: _formatSize(result.originalSize),
                    color: AppColors.textMuted,
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: AppColors.surfaceBorder,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  _StatCell(
                    label: 'Compressed',
                    value: _formatSize(result.compressedSize),
                    color: AppColors.success,
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: AppColors.surfaceBorder,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  _StatCell(
                    label: 'Saved',
                    value: _formatSize(result.savedBytes),
                    color: AppColors.cyan,
                  ),
                ],
              ),
              if (result.width != null) ...[
                const SizedBox(height: 12),
                Text(
                  '${result.width} × ${result.height} px  ·  ${result.format.toUpperCase()}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Action buttons
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () async {
                  final url = _cloudinaryDownloadUrl(result.compressedUrl);
                  final opened = await launchUrl(
                    Uri.parse(url),
                    webOnlyWindowName: '_blank',
                  );

                  if (!opened && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not start download.'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Download'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: compression.reset,
                icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                label: const Text('Compress another'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.surfaceBorder),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  String _cloudinaryDownloadUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.host.contains('cloudinary.com')) return url;

    final marker = '/image/upload/';
    if (!uri.path.contains(marker)) return url;

    return uri.replace(
      path: uri.path.replaceFirst(marker, '${marker}fl_attachment/'),
    ).toString();
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatCell(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: color,
              )),
          const SizedBox(height: 2),
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}

// Signature element: circular compression savings meter
class _SavingsMeterPainter extends CustomPainter {
  final double savings;
  const _SavingsMeterPainter({required this.savings});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = (size.width / 2) - 10;

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..color = AppColors.violetDim;

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [AppColors.violet, AppColors.cyan],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(
          center: Offset(cx, cy), radius: radius));

    const startAngle = -math.pi / 2;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: radius),
      startAngle,
      2 * math.pi,
      false,
      trackPaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: radius),
      startAngle,
      2 * math.pi * savings,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(_SavingsMeterPainter old) => old.savings != savings;
}
