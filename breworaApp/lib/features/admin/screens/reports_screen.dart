import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../Core/theme/app_colors.dart';
import '../../../Core/theme/app_theme.dart';
import '../../../Core/widgets/brewora_background.dart';
import '../../../Core/widgets/brewora_chart.dart';
import '../../../Core/widgets/status_badge.dart';
import '../models/admin_models.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _selectedTab = 0; // 0: Revenue, 1: Orders, 2: Customers
  bool _isMonthly = false; // false: Daily, true: Monthly
  int _dayOffset = 0; // 0 = today, -1 = yesterday, etc.

  static const List<String> _tabs = ['Revenue', 'Orders', 'Customers'];
  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  // Sample daily records (most recent last)
  static const List<int> _dailyRevenuePattern = [
    16400,
    18900,
    21200,
    17650,
    23100,
    21400,
    24750,
  ];
  static const List<int> _dailyOrdersPattern = [
    82,
    94,
    108,
    88,
    116,
    104,
    124,
  ];
  static const List<int> _dailyCustomersPattern = [
    64,
    72,
    85,
    69,
    91,
    83,
    98,
  ];

  static const List<List<double>> _monthlySeries = [
    [118.0, 132.5, 126.0, 148.2, 162.4, 184.6],
    [520, 580, 545, 640, 710, 742],
    [380, 410, 395, 460, 492, 518],
  ];

  static const List<String> _monthlyPeaks = [
    'NPR 184.6K',
    '742 Orders',
    '518 Guests',
  ];

  static const List<List<String>> _monthlyYLabels = [
    ['200k', '150k', '100k', '0k'],
    ['800', '600', '400', '0'],
    ['600', '400', '200', '0'],
  ];

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime get _selectedDate => _today.add(Duration(days: _dayOffset));

  int _indexForOffset(int offset) {
    final len = _dailyRevenuePattern.length;
    return ((len - 1) + offset) % len;
  }

  int get _selectedDayRevenue =>
      _dailyRevenuePattern[_indexForOffset(_dayOffset)];
  int get _selectedDayOrders =>
      _dailyOrdersPattern[_indexForOffset(_dayOffset)];
  int get _selectedDayCustomers =>
      _dailyCustomersPattern[_indexForOffset(_dayOffset)];

  String _formatDate(DateTime d) {
    final wd = _weekdays[d.weekday - 1];
    final mo = _months[d.month - 1];
    return '$wd, $mo ${d.day}';
  }

  List<String> get _dailyLabels {
    return List.generate(7, (i) {
      final date = _selectedDate.subtract(Duration(days: 6 - i));
      return _weekdays[date.weekday - 1];
    });
  }

  List<double> get _dailyValues {
    return List.generate(7, (i) {
      final idx = _indexForOffset(_dayOffset - (6 - i));
      return switch (_selectedTab) {
        0 => _dailyRevenuePattern[idx] / 1000.0,
        1 => _dailyOrdersPattern[idx].toDouble(),
        _ => _dailyCustomersPattern[idx].toDouble(),
      };
    });
  }

  String get _dailyPeakLabel {
    return switch (_selectedTab) {
      0 => 'NPR ${(_selectedDayRevenue / 1000).toStringAsFixed(1)}K',
      1 => '$_selectedDayOrders Orders',
      _ => '$_selectedDayCustomers Guests',
    };
  }

  static const List<List<String>> _dailyYLabels = [
    ['30k', '20k', '10k', '0k'],
    ['150', '100', '50', '0'],
    ['120', '80', '40', '0'],
  ];

  @override
  Widget build(BuildContext context) {
    final chartValues =
        _isMonthly ? _monthlySeries[_selectedTab] : _dailyValues;
    final chartLabels = _isMonthly
        ? const ['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
        : _dailyLabels;
    final chartPeak =
        _isMonthly ? _monthlyPeaks[_selectedTab] : _dailyPeakLabel;
    final chartYLabels =
        _isMonthly ? _monthlyYLabels[_selectedTab] : _dailyYLabels[_selectedTab];

    final summaryTitle = switch (_selectedTab) {
      0 => _isMonthly ? 'Monthly Revenue' : 'Total Revenue',
      1 => _isMonthly ? 'Monthly Orders' : 'Total Orders',
      _ => _isMonthly ? 'Monthly Customers' : 'Total Customers',
    };

    final summaryValue = switch (_selectedTab) {
      0 => _isMonthly ? 'NPR 8,71,700' : 'NPR 1,45,230',
      1 => _isMonthly ? '3,737' : '742',
      _ => _isMonthly ? '2,655' : '518',
    };

    final summaryTrend = switch (_selectedTab) {
      0 => '18%',
      1 => '12%',
      _ => '15%',
    };

    final selectedMetricValue = switch (_selectedTab) {
      0 => AdminMockData.formatNpr(_selectedDayRevenue),
      1 => '$_selectedDayOrders Orders',
      _ => '$_selectedDayCustomers Customers',
    };

    return Scaffold(
      body: BreworaBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const BreworaIcon(
                        FontAwesomeIcons.arrowLeft,
                        color: AppColors.textPrimary,
                        size: 18,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Reports',
                        style: AppTheme.headingStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Metric Segmented Pills
                      Row(
                        children: List.generate(_tabs.length, (index) {
                          final isSelected = _selectedTab == index;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: index == 0 ? 0 : 4,
                                right: index == _tabs.length - 1 ? 0 : 4,
                              ),
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedTab = index),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  height: 38,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.accent
                                        : AppColors.surfaceElevated,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.accent
                                          : AppColors.border,
                                    ),
                                  ),
                                  child: Text(
                                    _tabs[index],
                                    style: AppTheme.headingStyle(
                                      color: isSelected
                                          ? AppColors.onAccent
                                          : AppColors.textSecondary,
                                      fontSize: 13,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 14),

                      // Day Squares Selector Strip + Selected Day Sale Summary
                      SizedBox(
                        height: 66,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          reverse: true,
                          itemCount: 14,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final offset = -index;
                            final date = _today.add(Duration(days: offset));
                            final isSelected = _dayOffset == offset;
                            final isToday = offset == 0;
                            return GestureDetector(
                              onTap: () => setState(() => _dayOffset = offset),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                width: 52,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.accent
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.accent
                                        : AppColors.border,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _weekdays[date.weekday - 1],
                                      style: TextStyle(
                                        color: isSelected
                                            ? AppColors.onAccent
                                                .withValues(alpha: 0.78)
                                            : AppColors.textMuted,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${date.day}',
                                      style: AppTheme.headingStyle(
                                        color: isSelected
                                            ? AppColors.onAccent
                                            : AppColors.textPrimary,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Container(
                                      width: 4,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isToday
                                            ? (isSelected
                                                ? AppColors.onAccent
                                                : AppColors.accent)
                                            : Colors.transparent,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Compact Selected Day Sale Row
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const BreworaIcon(
                                  FontAwesomeIcons.calendarDay,
                                  color: AppColors.accent,
                                  size: 13,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _dayOffset == 0
                                      ? 'Today • ${_formatDate(_selectedDate)}'
                                      : _formatDate(_selectedDate),
                                  style: AppTheme.headingStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Text(
                                  selectedMetricValue,
                                  style: const TextStyle(
                                    color: AppColors.accent,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '• $_selectedDayOrders orders',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Sales Graph Card with Daily / Monthly switcher
                      Container(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                        decoration: BoxDecoration(
                          color: AppColors.surface.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _isMonthly ? 'Monthly Sales' : 'Daily Sales',
                                  style: AppTheme.headingStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceElevated,
                                    borderRadius: BorderRadius.circular(12),
                                    border:
                                        Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _PeriodChip(
                                        label: 'Daily',
                                        selected: !_isMonthly,
                                        onTap: () =>
                                            setState(() => _isMonthly = false),
                                      ),
                                      _PeriodChip(
                                        label: 'Monthly',
                                        selected: _isMonthly,
                                        onTap: () =>
                                            setState(() => _isMonthly = true),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            BreworaAreaChart(
                              values: chartValues,
                              labels: chartLabels,
                              highlightLabel: chartPeak,
                              showYAxis: true,
                              yAxisLabels: chartYLabels,
                              height: 185,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Summary Metric Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    summaryTitle,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    summaryValue,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const BreworaIcon(
                                        FontAwesomeIcons.arrowUp,
                                        color: AppColors.success,
                                        size: 11,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        summaryTrend,
                                        style: const TextStyle(
                                          color: AppColors.success,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const MiniBarChart(height: 44),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Top Dishes
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Top Dishes',
                            style: AppTheme.headingStyle(fontSize: 17.5),
                          ),
                          const Row(
                            children: [
                              Text(
                                'View All',
                                style: TextStyle(
                                  color: AppColors.accent,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(width: 5),
                              BreworaIcon(
                                FontAwesomeIcons.arrowRight,
                                color: AppColors.accent,
                                size: 11,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...AdminMockData.topDishes.map(
                        (dish) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                FoodThumbnail(
                                  icon: dish.icon,
                                  accentColor: dish.accentColor,
                                  imagePath: dish.imagePath,
                                  size: 48,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        dish.name,
                                        style: AppTheme.headingStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${dish.ordersCount} orders',
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const BreworaIcon(
                                  FontAwesomeIcons.chevronRight,
                                  color: AppColors.textMuted,
                                  size: 13,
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
            ],
          ),
        ),
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: AppTheme.headingStyle(
            color: selected ? AppColors.onAccent : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
