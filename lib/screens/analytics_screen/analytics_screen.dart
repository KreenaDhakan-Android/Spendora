import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../widgets/bottom_nav.dart';

// Data for one period (This Month / Last Month / This Year)
class _PeriodData {
  final List<String> labels;
  final List<int> values;
  final int maxY;
  final List<int> categories; // Food, Shopping, Travel, Others
  final int avgDaily;
  final int change; // % change vs previous period (positive = spent more)

  const _PeriodData({
    required this.labels,
    required this.values,
    required this.maxY,
    required this.categories,
    required this.avgDaily,
    required this.change,
  });
}

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int selectedIndex = 1; // Analytics tab in the bottom nav
  int _period = 0;

  static const List<String> _tabs = ['This Month', 'Last Month', 'This Year'];

  static const List<String> _categoryNames = [
    'Food',
    'Shopping',
    'Travel',
    'Others',
  ];

  static const List<_PeriodData> _data = [
    // This Month
    _PeriodData(
      labels: ['Week 1', 'Week 2', 'Week 3', 'Week 4'],
      values: [4800, 6200, 5750, 8000],
      maxY: 9000,
      categories: [8500, 6200, 4000, 6050],
      avgDaily: 825,
      change: 12,
    ),
    // Last Month
    _PeriodData(
      labels: ['Week 1', 'Week 2', 'Week 3', 'Week 4'],
      values: [5100, 5900, 4800, 6300],
      maxY: 9000,
      categories: [7400, 5900, 3300, 5500],
      avgDaily: 737,
      change: -3,
    ),
    // This Year (last 5 months)
    _PeriodData(
      labels: ['Jul', 'Aug', 'Sep', 'Oct', 'Nov'],
      values: [19800, 21300, 23400, 22100, 24750],
      maxY: 30000,
      categories: [82000, 61500, 48000, 54500],
      avgDaily: 745,
      change: 5,
    ),
  ];

  List<Color> get _categoryColors => const [
    AppColors.foodColor,
    AppColors.shoppingColor,
    AppColors.travelColor,
    AppColors.otherColor,
  ];

  // Indian number format: 24750 -> ₹24,750 | 246000 -> ₹2,46,000
  String _inr(int v) {
    final s = v.toString();
    if (s.length <= 3) return '₹$s';
    final last3 = s.substring(s.length - 3);
    final rest = s.substring(0, s.length - 3);
    final b = StringBuffer();
    for (int i = 0; i < rest.length; i++) {
      if (i > 0 && (rest.length - i) % 2 == 0) b.write(',');
      b.write(rest[i]);
    }
    return '₹${b.toString()},$last3';
  }

  String _k(int v) {
    if (v == 0) return '0';
    if (v % 1000 == 0) return '${v ~/ 1000}k';
    return '${(v / 1000).toStringAsFixed(1)}k';
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final width = screenSize.width;
    final data = _data[_period];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(context, width, screenSize.height),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.05),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: screenSize.height * 0.025),

                    // Spending trend
                    _fadeSlide(
                      index: 0,
                      child: _sectionTitle('Spending Trend', width),
                    ),
                    SizedBox(height: screenSize.height * 0.012),
                    _fadeSlide(
                      index: 1,
                      child: _buildBarChartCard(width, data),
                    ),

                    SizedBox(height: screenSize.height * 0.025),

                    // Category breakdown
                    _fadeSlide(
                      index: 2,
                      child: _sectionTitle('Category Breakdown', width),
                    ),
                    SizedBox(height: screenSize.height * 0.012),
                    _fadeSlide(
                      index: 3,
                      child: _buildCategoryCard(width, screenSize.height, data),
                    ),

                    SizedBox(height: screenSize.height * 0.02),

                    // Average daily spend
                    _fadeSlide(
                      index: 4,
                      child: _buildAverageCard(width, screenSize.height, data),
                    ),

                    SizedBox(height: screenSize.height * 0.025),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      // Bottom Navigation
      bottomNavigationBar: BottomNav(
        selectedIndex: selectedIndex,
        onItemTapped: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Header + period tabs
  // ---------------------------------------------------------------------------
  Widget _buildHeader(BuildContext context, double width, double height) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.darkPurple,
            AppColors.deepPurple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withOpacity(0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -35,
              child: Container(
                height: 150,
                width: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white.withOpacity(0.07),
                ),
              ),
            ),
            Positioned(
              left: -30,
              bottom: 20,
              child: Container(
                height: 90,
                width: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white.withOpacity(0.05),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                width * 0.06,
                MediaQuery.of(context).padding.top + height * 0.025,
                width * 0.06,
                height * 0.025,
              ),
              child: Column(
                children: [
                  // Title row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Analytics',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: (width * 0.052).clamp(18.0, 23.0),
                            fontWeight: FontWeight.bold,
                            color: AppColors.whiteText,
                          ),
                        ),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.white.withOpacity(0.15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Export is coming soon.'),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.ios_share_rounded,
                          color: AppColors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: height * 0.02),

                  // Period tabs
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: List.generate(_tabs.length, (i) {
                        final bool active = i == _period;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _period = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOut,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                gradient: active
                                    ? const LinearGradient(
                                  colors: [
                                    AppColors.darkPurple,
                                    AppColors.deepPurple,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                                    : null,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: active
                                    ? [
                                  BoxShadow(
                                    color: AppColors.deepPurple
                                        .withOpacity(0.30),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                                    : null,
                              ),
                              child: Center(
                                child: Text(
                                  _tabs[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: (width * 0.033).clamp(11.0, 14.0),
                                    fontWeight: active
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: active
                                        ? AppColors.white
                                        : AppColors.secondaryText,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Bar chart
  // ---------------------------------------------------------------------------
  Widget _buildBarChartCard(double width, _PeriodData data) {
    const double chartH = 150;
    final int maxValue = data.values.reduce(math.max);
    final List<int> ticks = List.generate(4, (i) => (data.maxY ~/ 3) * i);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        width * 0.035,
        width * 0.05,
        width * 0.035,
        width * 0.035,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withOpacity(0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Y axis labels
          SizedBox(
            width: 34,
            height: chartH + 14,
            child: Stack(
              children: ticks.map((t) {
                final double y = chartH - (t / data.maxY) * chartH;
                return Positioned(
                  top: y - 7,
                  right: 6,
                  child: Text(
                    _k(t),
                    style: TextStyle(
                      fontSize: width * 0.028,
                      color: AppColors.secondaryText,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Grid + bars + labels
          Expanded(
            child: Column(
              children: [
                SizedBox(
                  height: chartH,
                  child: Stack(
                    children: [
                      // Grid lines
                      ...ticks.map((t) {
                        final double y = chartH - (t / data.maxY) * chartH;
                        return Positioned(
                          top: y,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 1,
                            color: AppColors.cardBorder.withOpacity(0.8),
                          ),
                        );
                      }),

                      // Bars
                      Row(
                        children: List.generate(data.values.length, (i) {
                          final int v = data.values[i];
                          final bool isMax = v == maxValue;
                          final double targetH = (v / data.maxY) * chartH;

                          return Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                widthFactor: 0.5,
                                child: TweenAnimationBuilder<double>(
                                  key: ValueKey('bar_${_period}_$i'),
                                  tween: Tween<double>(begin: 0, end: 1),
                                  duration:
                                  Duration(milliseconds: 600 + (i * 120)),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, value, _) {
                                    final double barH = targetH * value;

                                    return SizedBox(
                                      height: chartH,
                                      child: Stack(
                                        alignment: Alignment.bottomCenter,
                                        clipBehavior: Clip.none,
                                        children: [
                                          // Bar
                                          Container(
                                            height: barH,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: isMax
                                                    ? const [
                                                  AppColors.deepPurple,
                                                  AppColors.darkPurple,
                                                ]
                                                    : [
                                                  AppColors.deepPurple.withOpacity(0.55),
                                                  AppColors.deepPurple.withOpacity(0.30),
                                                ],
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                              ),
                                              borderRadius: const BorderRadius.only(
                                                topLeft: Radius.circular(8),
                                                topRight: Radius.circular(8),
                                              ),
                                            ),
                                          ),

                                          // Amount label above the tallest bar
                                          if (isMax)
                                            Positioned(
                                              bottom: barH + 4,
                                              left: -8,
                                              right: -8,
                                              child: Opacity(
                                                opacity: value.clamp(0.0, 1.0),
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(
                                                    _inr(v),
                                                    style: TextStyle(
                                                      fontSize: width * 0.026,
                                                      fontWeight: FontWeight.bold,
                                                      color: AppColors.deepPurple,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: data.labels
                      .map(
                        (l) => Expanded(
                      child: Center(
                        child: Text(
                          l,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: width * 0.028,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ),
                    ),
                  )
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Category donut + legend
  // ---------------------------------------------------------------------------
  Widget _buildCategoryCard(double width, double height, _PeriodData data) {
    final int total = data.categories.fold<int>(0, (a, b) => a + b);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.035,
        vertical: height * 0.02,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withOpacity(0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            height: width * 0.37,
            width: width * 0.37,
            child: Stack(
              alignment: Alignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  key: ValueKey('donut_$_period'),
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 1100),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return CustomPaint(
                      size: Size(width * 0.37, width * 0.37),
                      painter: CategoryDonutPainter(
                        values: data.categories,
                        colors: _categoryColors,
                        progress: value,
                      ),
                    );
                  },
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(
                        fontSize: width * 0.027,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    Text(
                      _inr(total),
                      style: TextStyle(
                        fontSize: width * 0.03,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: width * 0.035),
          Expanded(
            child: Column(
              children: List.generate(_categoryNames.length, (i) {
                final int percent =
                total == 0 ? 0 : ((data.categories[i] / total) * 100).round();
                return _legendItem(
                  _categoryColors[i],
                  _categoryNames[i],
                  '$percent%',
                  context,
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendItem(
      Color color,
      String title,
      String value,
      BuildContext context,
      ) {
    final width = MediaQuery.of(context).size.width;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.022,
        vertical: width * 0.012,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            height: 9,
            width: 9,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.35),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          SizedBox(width: width * 0.018),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: width * 0.031,
                color: AppColors.primaryText,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: width * 0.029,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Average daily spend
  // ---------------------------------------------------------------------------
  Widget _buildAverageCard(double width, double height, _PeriodData data) {
    final bool increased = data.change > 0;
    final Color trendColor =
    increased ? AppColors.expenseRed : AppColors.incomeGreen;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.04,
        vertical: height * 0.018,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.lightPurple,
            AppColors.lightCardBackground,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.white.withOpacity(0.8),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withOpacity(0.10),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: width * 0.12,
            width: width * 0.12,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppColors.deepPurple,
                  AppColors.darkPurple,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.deepPurple.withOpacity(0.30),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.insights_rounded,
              color: AppColors.white,
              size: 26,
            ),
          ),
          SizedBox(width: width * 0.035),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Average Daily Spend',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: width * 0.032,
                    color: AppColors.secondaryText,
                  ),
                ),
                SizedBox(height: height * 0.004),
                Text(
                  _inr(data.avgDaily),
                  style: TextStyle(
                    fontSize: width * 0.055,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: trendColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  increased
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  color: trendColor,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  '${data.change.abs()}%',
                  style: TextStyle(
                    color: trendColor,
                    fontSize: width * 0.032,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Shared helpers
  // ---------------------------------------------------------------------------
  Widget _sectionTitle(String title, double width) {
    return Row(
      children: [
        Container(
          height: 18,
          width: 4,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.deepPurple,
                AppColors.darkPurple,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: width * 0.043,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryText,
          ),
        ),
      ],
    );
  }

  // Fade + slide-up entrance animation
  Widget _fadeSlide({required Widget child, int index = 0}) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + (index * 130)),
      curve: Curves.easeOutCubic,
      builder: (context, value, builtChild) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - value)),
            child: builtChild,
          ),
        );
      },
      child: child,
    );
  }
}

// Donut chart for category breakdown
class CategoryDonutPainter extends CustomPainter {
  final List<int> values;
  final List<Color> colors;
  final double progress;

  CategoryDonutPainter({
    required this.values,
    required this.colors,
    this.progress = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const fullCircle = 2 * math.pi;
    const gap = 0.035;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.16
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.width * 0.34,
    );

    // Background track
    paint.color = AppColors.lightPurple.withOpacity(0.5);
    canvas.drawArc(rect, 0, fullCircle, false, paint);

    final total = values.fold<int>(0, (a, b) => a + b);
    if (total == 0) return;

    double startAngle = -math.pi / 2;

    for (int i = 0; i < values.length; i++) {
      final fullSweep = (values[i] / total) * fullCircle;
      final sweepAngle = math.max(0.0, fullSweep - gap) * progress;

      paint.color = colors[i];

      canvas.drawArc(
        rect,
        startAngle + (gap / 2),
        sweepAngle,
        false,
        paint,
      );

      startAngle += fullSweep;
    }
  }

  @override
  bool shouldRepaint(covariant CategoryDonutPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.values != values ||
        oldDelegate.colors != colors;
  }
}