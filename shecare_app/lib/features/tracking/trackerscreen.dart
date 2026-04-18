import 'package:flutter/material.dart';
import 'package:shecare_app/features/profile/profile.dart';
import 'cycle_data_service.dart';

class TrackerScreen extends StatefulWidget {
  final bool isJuniorMode;

  const TrackerScreen({super.key, required this.isJuniorMode});

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  CycleData? _cycleData;
  bool _isLoading = true;

  // Which day index is selected in the calendar strip
  int _selectedDayIndex = 0;

  // Current month shown in the calendar strip
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month, 1);
    _selectedDayIndex = now.day - 1; // Default: today
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await CycleDataService.load();
    if (mounted) {
      setState(() {
        _cycleData = data;
        _isLoading = false;
      });
    }
  }

  // ----------------------------------------------------------------
  // LOG PERIOD BOTTOM SHEET
  // ----------------------------------------------------------------
  void _showLogPeriodSheet() {
    DateTime selectedDate = CycleDataService.today();
    int cycleLength = _cycleData?.cycleLength ?? 28;
    int periodDuration = _cycleData?.periodDuration ?? 5;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 30,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  const Text(
                    'Log Period Start',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF884371),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'When did your last period start?',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 24),

                  // Date picker button
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                        builder: (ctx, child) => Theme(
                          data: Theme.of(ctx).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: Color(0xFF884371),
                              onPrimary: Colors.white,
                              onSurface: Colors.black87,
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (picked != null) {
                        setSheetState(() => selectedDate = picked);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCF0F5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF884371).withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            color: Color(0xFF884371),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF884371),
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.chevron_right,
                            color: Color(0xFF884371),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Cycle length slider
                  _buildSliderRow(
                    label: 'Cycle Length',
                    value: cycleLength.toDouble(),
                    min: 21,
                    max: 35,
                    unit: 'days',
                    onChanged: (v) =>
                        setSheetState(() => cycleLength = v.round()),
                  ),

                  const SizedBox(height: 16),

                  // Period duration slider
                  _buildSliderRow(
                    label: 'Period Duration',
                    value: periodDuration.toDouble(),
                    min: 2,
                    max: 8,
                    unit: 'days',
                    onChanged: (v) =>
                        setSheetState(() => periodDuration = v.round()),
                  ),

                  const SizedBox(height: 30),

                  // Save button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        setState(() => _isLoading = true);
                        final updated = await CycleDataService.logNewPeriod(
                          periodStartDate: selectedDate,
                          cycleLengthOverride: cycleLength,
                          periodDurationOverride: periodDuration,
                        );
                        if (mounted) {
                          setState(() {
                            _cycleData = updated;
                            _isLoading = false;
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF884371),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                      ),
                      child: const Text(
                        'Save Period',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSliderRow({
    required String label,
    required double value,
    required double min,
    required double max,
    required String unit,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
            Text(
              '${value.round()} $unit',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF884371),
                fontSize: 14,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: const Color(0xFF884371),
            inactiveTrackColor: const Color(0xFF884371).withValues(alpha: 0.2),
            thumbColor: const Color(0xFF884371),
            overlayColor: const Color(0xFF884371).withValues(alpha: 0.1),
            trackHeight: 4,
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: (max - min).round(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------------
  // BUILD
  // ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFEFEF),
      body: Column(
        children: [
          _buildHeaderSection(),
          Expanded(child: _buildBodyContent()),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------
  // HEADER
  // ----------------------------------------------------------------

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
      decoration: BoxDecoration(
        color: const Color(0xFF884371),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Navigation row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Log Period button
              GestureDetector(
                onTap: _showLogPeriodSheet,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'Log Period',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Avatar → Profile
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  );
                },
                child: Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6A5AE0),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.person, color: Colors.white),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Calendar strip
          _buildCalendarStrip(),

          const SizedBox(height: 30),

          // Countdown display
          _buildCountdown(),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------
  // CALENDAR STRIP — shows real dates of current month
  // ----------------------------------------------------------------

  Widget _buildCalendarStrip() {
    final now = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(
      _currentMonth.year,
      _currentMonth.month,
    );

    // Compute period days to highlight (pink)
    final Set<DateTime> periodDays = _cycleData != null
        ? CycleDataService.getPeriodDaysInMonth(_cycleData!, _currentMonth)
        : {};

    return Column(
      children: [
        // Month label
        Text(
          _monthLabel(_currentMonth),
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 62,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: daysInMonth,
            physics: const BouncingScrollPhysics(),
            controller: ScrollController(
              initialScrollOffset: (_selectedDayIndex * 58.0).clamp(
                0,
                double.infinity,
              ),
            ),
            itemBuilder: (context, index) {
              final date = DateTime(
                _currentMonth.year,
                _currentMonth.month,
                index + 1,
              );
              final isToday =
                  now.day == index + 1 &&
                  now.month == _currentMonth.month &&
                  now.year == _currentMonth.year;
              final isSelected = _selectedDayIndex == index;
              final isPeriodDay = periodDays.contains(
                DateTime(date.year, date.month, date.day),
              );

              return GestureDetector(
                onTap: () => setState(() => _selectedDayIndex = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 46,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white
                        : isPeriodDay
                        ? const Color(0xFFE8A0BF).withValues(alpha: 0.7)
                        : const Color(0xFFEBCFCE).withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(16),
                    border: isToday
                        ? Border.all(color: Colors.white, width: 2)
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _dayLetter(date.weekday),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? const Color(0xFF884371)
                              : Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? const Color(0xFF884371)
                              : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------------
  // COUNTDOWN
  // ----------------------------------------------------------------

  Widget _buildCountdown() {
    if (_isLoading) {
      return const CircularProgressIndicator(color: Colors.white);
    }

    if (_cycleData == null) {
      return Column(
        children: [
          const Icon(Icons.touch_app_outlined, color: Colors.white54, size: 48),
          const SizedBox(height: 8),
          const Text(
            'Tap "Log Period" to start',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 4),
          const Text(
            'We\'ll predict your next period',
            style: TextStyle(color: Colors.white38, fontSize: 13),
          ),
        ],
      );
    }

    final days = CycleDataService.daysUntilNextPeriod(_cycleData!);
    final isActive = CycleDataService.isPeriodActive(_cycleData!);

    String countText;
    String subtitleText;
    Color countColor;

    if (isActive) {
      final dayOfPeriod = CycleDataService.currentCycleDay(_cycleData!);
      countText = 'Day $dayOfPeriod';
      subtitleText = 'of your period';
      countColor = Colors.redAccent.shade100;
    } else if (days == 0) {
      countText = 'Today';
      subtitleText = 'Period expected today';
      countColor = Colors.redAccent.shade100;
    } else if (days > 0) {
      countText = '$days';
      subtitleText = 'Days to Period';
      countColor = Colors.white;
    } else {
      countText = '${days.abs()}';
      subtitleText = 'Days Overdue';
      countColor = Colors.amber.shade200;
    }

    return Column(
      children: [
        Text(
          countText,
          style: TextStyle(
            fontSize: 90,
            color: countColor,
            fontWeight: FontWeight.bold,
            height: 1.0,
          ),
        ),
        Text(
          subtitleText,
          style: const TextStyle(
            fontSize: 18,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------------
  // BODY — Phase card + cycle info
  // ----------------------------------------------------------------

  Widget _buildBodyContent() {
    return ListView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      children: [
        const Text(
          'Your Cycle',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 15),

        if (_cycleData == null)
          _buildNoDataCard()
        else ...[
          _buildPhaseCard(),
          const SizedBox(height: 15),
          _buildCycleStatsRow(),
          const SizedBox(height: 15),
          _buildNextPeriodCard(),
        ],

        const SizedBox(height: 80),
      ],
    );
  }

  // No data state
  Widget _buildNoDataCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.favorite_border, size: 48, color: Color(0xFF884371)),
          const SizedBox(height: 12),
          const Text(
            'No period data yet',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap "Log Period" above to record your last period start date. We\'ll calculate your cycle and predict future periods automatically.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _showLogPeriodSheet,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF884371),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: const Text(
              'Log My Period',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Cycle phase card
  Widget _buildPhaseCard() {
    final phase = CycleDataService.getCyclePhase(_cycleData!);
    final tip = widget.isJuniorMode ? phase.juniorTip : phase.description;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF884371), Color(0xFFBE6990)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF884371).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(phase.emoji, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  phase.displayName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tip,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Stats row: cycle day, length, duration
  Widget _buildCycleStatsRow() {
    final day = CycleDataService.currentCycleDay(_cycleData!);
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            label: 'Cycle Day',
            value: '$day',
            icon: Icons.today_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            label: 'Cycle Length',
            value: '${_cycleData!.cycleLength}d',
            icon: Icons.loop_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            label: 'Period',
            value: '${_cycleData!.periodDuration}d',
            icon: Icons.water_drop_outlined,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF884371), size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF884371),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Next period predicted date card
  Widget _buildNextPeriodCard() {
    final nextDate = CycleDataService.getNextPeriodDate(_cycleData!);
    final days = CycleDataService.daysUntilNextPeriod(_cycleData!);

    final months = [
      '',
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
    final dateStr =
        '${nextDate.day} ${months[nextDate.month]} ${nextDate.year}';

    String statusStr;
    Color statusColor;
    if (days < 0) {
      statusStr = '${days.abs()} days overdue';
      statusColor = Colors.orange.shade700;
    } else if (days == 0) {
      statusStr = 'Expected today!';
      statusColor = Colors.red;
    } else {
      statusStr = 'in $days days';
      statusColor = const Color(0xFF884371);
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFCF0F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.event_outlined,
              color: Color(0xFF884371),
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Next Period',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 3),
                Text(
                  dateStr,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statusStr,
              style: TextStyle(
                color: statusColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------
  // HELPERS
  // ----------------------------------------------------------------

  String _monthLabel(DateTime dt) {
    const months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[dt.month]} ${dt.year}';
  }

  String _dayLetter(int weekday) {
    const days = ['', 'M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return days[weekday];
  }
}
