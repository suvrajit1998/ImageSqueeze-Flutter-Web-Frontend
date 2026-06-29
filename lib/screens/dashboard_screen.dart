import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/compression_provider.dart';
import '../widgets/upload_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CompressionProvider>().loadStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cp = context.watch<CompressionProvider>();
    final auth = context.watch<AuthProvider>();
    final stats = cp.stats;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, ${auth.user?['full_name']?.split(' ').first ?? 'there'} 👋',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ready to compress?',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Stats cards
          if (stats != null) ...[
            _StatsGrid(stats: stats),
            const SizedBox(height: 24),
          ],

          // Upload area
          Text('Compress image',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          const UploadWidget(),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final Map<String, dynamic> stats;
  const _StatsGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    final cards = [
      _StatData(
        label: 'Images compressed',
        value: '${stats['total_images_compressed'] ?? 0}',
        icon: Icons.image_outlined,
        color: AppColors.violet,
        dimColor: AppColors.violetDim,
      ),
      _StatData(
        label: 'Total saved',
        value: _fmtBytes(stats['total_bytes_saved'] ?? 0),
        icon: Icons.savings_outlined,
        color: AppColors.cyan,
        dimColor: AppColors.cyanDim,
      ),
      _StatData(
        label: 'Avg. savings',
        value: '${(stats['average_savings_percent'] ?? 0).toStringAsFixed(1)}%',
        icon: Icons.trending_down_rounded,
        color: AppColors.success,
        dimColor: AppColors.successDim,
      ),
    ];

    return LayoutBuilder(
      builder: (_, constraints) {
        final cols = constraints.maxWidth < 400 ? 1 : 3;
        return GridView.count(
          crossAxisCount: cols,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.6,
          children: cards.map((c) => _StatCard(data: c)).toList(),
        );
      },
    );
  }

  String _fmtBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}

class _StatData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color dimColor;
  const _StatData(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color,
      required this.dimColor});
}

class _StatCard extends StatelessWidget {
  final _StatData data;
  const _StatCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: data.dimColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(data.icon, color: data.color, size: 18),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.value,
                style: TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: data.color,
                ),
              ),
              Text(
                data.label,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
