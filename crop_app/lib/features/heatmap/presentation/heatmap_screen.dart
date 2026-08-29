import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cropshield_ai/core/constants/constants.dart';
import 'package:cropshield_ai/core/widgets/state_widgets.dart';
import 'package:cropshield_ai/services/sync_service.dart';
import 'package:cropshield_ai/data/models/outbreak_alert.dart';

class HeatmapScreen extends ConsumerStatefulWidget {
  const HeatmapScreen({super.key});

  @override
  ConsumerState<HeatmapScreen> createState() => _HeatmapScreenState();
}

class _HeatmapScreenState extends ConsumerState<HeatmapScreen>
    with SingleTickerProviderStateMixin {
  List<OutbreakAlert> _alerts = [];
  List<Map<String, dynamic>> _heatmapData = [];
  bool _isLoading = true;
  String? _error;
  String? _selectedCropType;
  late AnimationController _animController;
  final MapController _mapController = MapController();

  // Default center: India
  static const LatLng _defaultCenter = LatLng(20.5937, 78.9629);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..forward();
    _loadData();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final syncService = ref.read(syncServiceProvider);
      final heatmapData = await syncService.getHeatmapData(
        cropType: _selectedCropType,
      );
      final alerts = await syncService.getNearbyAlerts(
        latitude: _defaultCenter.latitude,
        longitude: _defaultCenter.longitude,
        cropType: _selectedCropType,
      );

      if (mounted) {
        setState(() {
          _heatmapData = heatmapData;
          _alerts = alerts;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Disease Heatmap'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _centerOnIndia,
            tooltip: 'Center on India',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingState(message: 'Loading heatmap data...')
          : _error != null && _heatmapData.isEmpty && _alerts.isEmpty
              ? ErrorState(
                  message: _error,
                  onRetry: _loadData,
                )
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    return CustomScrollView(
      slivers: [
        // Stats Bar
        SliverToBoxAdapter(child: _buildStatsRow()),

        // Real Map with Heatmap
        SliverToBoxAdapter(child: _buildRealMap()),

        // Alerts Section
        if (_alerts.isNotEmpty) SliverToBoxAdapter(child: _buildAlertsHeader()),

        // Alert Cards
        if (_alerts.isNotEmpty)
          SliverToBoxAdapter(
            child: SizedBox(
              height: 130,
              child: _buildAlertsList(),
            ),
          ),

        // Outbreak Hotspots
        SliverToBoxAdapter(child: _buildHotspotsHeader()),
        SliverToBoxAdapter(child: _buildHotspotsList()),

        // Legend
        SliverToBoxAdapter(child: _buildLegend()),
        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }

  Widget _buildStatsRow() {
    final totalReports = _alerts.fold<int>(
      0,
      (sum, alert) => sum + alert.reportCount,
    );
    final highRiskZones = _alerts.where((a) => a.severity == 'high').length;

    return FadeTransition(
      opacity: _animController,
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.md),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.radiusMd,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _StatCard(
              value: '${_alerts.length}',
              label: 'Outbreaks',
              icon: Icons.location_on,
              color: AppColors.primary,
            ),
            _StatCard(
              value: '$totalReports',
              label: 'Reports',
              icon: Icons.description,
              color: AppColors.accent,
            ),
            _StatCard(
              value: '$highRiskZones',
              label: 'High Risk',
              icon: Icons.warning_amber,
              color: AppColors.riskHigh,
            ),
            _StatCard(
              value: '${_heatmapData.length}',
              label: 'Zones',
              icon: Icons.grid_on,
              color: AppColors.riskMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRealMap() {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _animController, curve: const Interval(0.2, 1.0)),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        height: 350,
        decoration: BoxDecoration(
          borderRadius: AppRadius.radiusLg,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: AppRadius.radiusLg,
          child: Stack(
            children: [
              // Real OpenStreetMap
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _defaultCenter,
                  initialZoom: 5.0,
                  minZoom: 3.0,
                  maxZoom: 18.0,
                ),
                children: [
                  // Tile layer (OpenStreetMap)
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.cropshield.ai',
                  ),

                  // Heatmap circle layer (large semi-transparent circles)
                  CircleLayer(
                    circles: _buildHeatmapCircles(),
                  ),

                  // Alert marker layer
                  MarkerLayer(
                    markers: _buildAlertMarkers(),
                  ),
                ],
              ),

              // Map attribution
              Positioned(
                bottom: 4,
                left: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '© OpenStreetMap contributors',
                    style: AppTypography.caption.copyWith(fontSize: 8),
                  ),
                ),
              ),

              // Empty state overlay
              if (_alerts.isEmpty && _heatmapData.isEmpty)
                Positioned.fill(
                  child: Container(
                    color: Colors.white.withValues(alpha: 0.7),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.map, size: 48, color: AppColors.textDisabled),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'No outbreak data yet',
                            style: AppTypography.titleMedium.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Reports will appear as farmers scan crops',
                            style: AppTypography.bodySmall.copyWith(color: AppColors.textDisabled),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<CircleMarker> _buildHeatmapCircles() {
    final List<CircleMarker> circles = [];

    for (final alert in _alerts) {
      if (alert.latitude == null || alert.longitude == null) continue;

      final point = LatLng(alert.latitude!, alert.longitude!);
      final radius = 8000.0 + (alert.reportCount * 2000.0); // 8-28km radius

      Color circleColor;
      if (alert.severity == 'high') {
        circleColor = AppColors.riskHigh;
      } else if (alert.severity == 'medium') {
        circleColor = AppColors.riskMedium;
      } else {
        circleColor = AppColors.riskLow;
      }

      circles.add(
        CircleMarker(
          point: point,
          radius: radius,
          useRadiusInMeter: true,
          color: circleColor.withValues(alpha: 0.15),
          borderColor: circleColor.withValues(alpha: 0.3),
          borderStrokeWidth: 1.5,
        ),
      );
    }

    // Add heatmap circles from grid data
    for (final cell in _heatmapData) {
      final lat = cell['latitude']?.toDouble();
      final lon = cell['longitude']?.toDouble();
      final count = cell['count'] as int? ?? 0;

      if (lat == null || lon == null || count == 0) continue;

      final point = LatLng(lat, lon);
      final radius = 5000.0 + (count * 1500.0);

      final color = _getHeatmapColor(count / 10);

      circles.add(
        CircleMarker(
          point: point,
          radius: radius,
          useRadiusInMeter: true,
          color: color.withValues(alpha: 0.12),
          borderColor: color.withValues(alpha: 0.25),
          borderStrokeWidth: 1.0,
        ),
      );
    }

    return circles;
  }

  List<Marker> _buildAlertMarkers() {
    final List<Marker> markers = [];

    for (int i = 0; i < _alerts.length; i++) {
      final alert = _alerts[i];
      if (alert.latitude == null || alert.longitude == null) continue;

      final point = LatLng(alert.latitude!, alert.longitude!);
      final color = _getRiskColorFromLevel(alert.severity);

      markers.add(
        Marker(
          point: point,
          width: 40,
          height: 40,
          child: GestureDetector(
            onTap: () => _showAlertDetails(alert),
            child: TweenAnimationBuilder<double>(
              duration: Duration(milliseconds: 400 + (i * 100)),
              tween: Tween(begin: 0, end: 1),
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '${alert.reportCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
    }

    return markers;
  }

  void _showAlertDetails(OutbreakAlert alert) {
    final color = _getRiskColorFromLevel(alert.severity);

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    alert.severity.toUpperCase(),
                    style: AppTypography.labelLarge.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    alert.diseaseName,
                    style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _DetailRow(icon: Icons.grass, label: 'Crop', value: alert.cropType.toUpperCase()),
            _DetailRow(icon: Icons.bug_report, label: 'Disease', value: alert.diseaseName),
            _DetailRow(icon: Icons.description, label: 'Reports', value: '${alert.reportCount}'),
            _DetailRow(icon: Icons.location_on, label: 'Distance', value: alert.distanceText),
            _DetailRow(
              icon: Icons.access_time,
              label: 'Last Reported',
              value: _formatTime(alert.lastReported),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  void _centerOnIndia() {
    _mapController.move(_defaultCenter, 5.0);
  }

  Widget _buildAlertsHeader() {
    final nearbyAlerts = _alerts.where((a) => a.isNearby).toList();
    if (nearbyAlerts.isEmpty) return const SizedBox.shrink();

    return FadeTransition(
      opacity: CurvedAnimation(parent: _animController, curve: const Interval(0.4, 1.0)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
        child: Row(
          children: [
            const Icon(Icons.warning_amber, size: 20, color: AppColors.riskHigh),
            const SizedBox(width: AppSpacing.xs),
            Text(
              'Nearby Outbreak Alerts',
              style: AppTypography.labelLarge.copyWith(color: AppColors.riskHigh),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.riskHigh.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${nearbyAlerts.length}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.riskHigh,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertsList() {
    final nearbyAlerts = _alerts.where((a) => a.isNearby).toList();
    final otherAlerts = _alerts.where((a) => !a.isNearby).toList();
    final allAlerts = [...nearbyAlerts, ...otherAlerts];

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      itemCount: allAlerts.length.clamp(0, 8),
      itemBuilder: (context, index) {
        final alert = allAlerts[index];
        return _buildAlertCard(alert);
      },
    );
  }

  Widget _buildAlertCard(OutbreakAlert alert) {
    final riskColor = _getRiskColorFromLevel(alert.severity);

    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: AppSpacing.sm),
      child: Card(
        color: alert.isUrgent
            ? AppColors.riskHigh.withValues(alpha: 0.08)
            : AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: riskColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      alert.severity.toUpperCase(),
                      style: AppTypography.caption.copyWith(
                        color: riskColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (alert.isUrgent)
                    const Icon(Icons.warning_amber, size: 14, color: AppColors.riskHigh),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                alert.diseaseName,
                style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '${alert.reportCount} reports • ${alert.distanceText}',
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
              const Spacer(),
              Row(
                children: [
                  Text(
                    alert.cropType.toUpperCase(),
                    style: AppTypography.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    alert.distanceText,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHotspotsHeader() {
    if (_heatmapData.isEmpty && _alerts.isEmpty) return const SizedBox.shrink();

    return FadeTransition(
      opacity: CurvedAnimation(parent: _animController, curve: const Interval(0.6, 1.0)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
        child: Row(
          children: [
            const Icon(Icons.local_fire_department, size: 20, color: AppColors.riskMedium),
            const SizedBox(width: AppSpacing.xs),
            Text('Outbreak Hotspots', style: AppTypography.labelLarge),
          ],
        ),
      ),
    );
  }

  Widget _buildHotspotsList() {
    // Use alerts as hotspots since they have location data
    final hotspots = _alerts
      ..sort((a, b) => b.reportCount.compareTo(a.reportCount));

    if (hotspots.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: AppColors.riskLow),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'No major outbreaks detected',
                  style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: hotspots.take(5).map((alert) {
        final color = _getRiskColorFromLevel(alert.severity);

        return FadeTransition(
          opacity: CurvedAnimation(parent: _animController, curve: const Interval(0.7, 1.0)),
          child: Container(
            margin: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 4,
            ),
            child: Card(
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${alert.reportCount}',
                      style: AppTypography.labelLarge.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                title: Text(
                  alert.diseaseName,
                  style: AppTypography.bodyMedium,
                ),
                subtitle: Text(
                  '${alert.cropType.toUpperCase()} • ${alert.distanceText}',
                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                ),
                trailing: Icon(
                  alert.severity == 'high' ? Icons.warning_amber : Icons.info_outline,
                  color: color,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLegend() {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _animController, curve: const Interval(0.8, 1.0)),
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.radiusMd,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Legend', style: AppTypography.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _LegendItem(color: AppColors.riskLow, label: 'Low Risk'),
                _LegendItem(color: AppColors.riskMedium, label: 'Medium'),
                _LegendItem(color: AppColors.riskHigh, label: 'High Risk'),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.circle, size: 10, color: AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  'Circle size = outbreak radius • Number = report count',
                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterDialog() {
    final crops = [
      ('All Crops', null, Icons.select_all),
      ('Rice', 'rice', Icons.grass),
      ('Wheat', 'wheat', Icons.grass),
      ('Tomato', 'tomato', Icons.circle),
      ('Cotton', 'cotton', Icons.cloud),
      ('Potato', 'potato', Icons.circle),
      ('Chilli', 'chilli', Icons.circle),
      ('Maize', 'maize', Icons.grass),
      ('Orange', 'orange', Icons.circle),
      ('Pomegranate', 'pomegranate', Icons.circle),
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter by Crop'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: crops.map((crop) {
            return _FilterOption(
              label: crop.$1,
              icon: crop.$3,
              isSelected: _selectedCropType == crop.$2,
              onTap: () {
                setState(() => _selectedCropType = crop.$2);
                Navigator.pop(context);
                _loadData();
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Color _getHeatmapColor(double intensity) {
    if (intensity < 0.3) return AppColors.riskLow;
    if (intensity < 0.6) return AppColors.riskMedium;
    return AppColors.riskHigh;
  }

  Color _getRiskColorFromLevel(String level) {
    switch (level) {
      case 'high': return AppColors.riskHigh;
      case 'medium': return AppColors.riskMedium;
      case 'low': return AppColors.riskLow;
      default: return AppColors.textSecondary;
    }
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTypography.titleMedium.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.sm),
          Text('$label: ', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
          Expanded(
            child: Text(value, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: AppTypography.caption),
      ],
    );
  }
}

class _FilterOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: isSelected
          ? const Icon(Icons.check, color: AppColors.primary)
          : null,
      onTap: onTap,
    );
  }
}
