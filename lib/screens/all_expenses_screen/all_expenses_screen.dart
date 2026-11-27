
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/bottom_nav.dart';
import 'package:spendora/models/expense_model.dart';
import 'package:spendora/screens/expense_details_screen/expense_details_screen.dart';
import 'package:spendora/screens/add_expense_screen/add_expense_screen.dart';
import 'package:spendora/services/expense_data_service.dart';

class AllExpensesScreen extends StatefulWidget {
  const AllExpensesScreen({super.key});

  @override
  State<AllExpensesScreen> createState() => _AllExpensesScreenState();
}

class _AllExpensesScreenState extends State<AllExpensesScreen> {
  int selectedIndex = 2; // History tab in the bottom nav

  static const List<String> _filters = [
    'All',
    'Food',
    'Shopping',
    'Travel',
    'Others',
  ];

  static const List<String> _sortOptions = [
    'Newest first',
    'Oldest first',
    'Highest amount',
    'Lowest amount',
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

  String _selectedFilter = 'All';
  int _sortIndex = 0;
  bool _searching = false;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();

  List<Expense> get _expenses {
    return context.read<ExpenseDataService>().expenses;
  }

  @override
  void initState() {
    super.initState();

    _loadExpenses();
  }

  // Load expenses from Firestore.
  Future<void> _loadExpenses() async {
    try {
      await context.read<ExpenseDataService>().loadExpenses();
    } catch (e) {
      debugPrint('Error loading expenses: $e');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------
  Color _colorFor(String category) {
    switch (category) {
      case 'Food':
        return AppColors.foodColor;
      case 'Shopping':
        return AppColors.shoppingColor;
      case 'Travel':
        return AppColors.travelColor;
      default:
        return AppColors.otherColor;
    }
  }

  // Indian number format, preserving up to two decimal places.
  String _inr(num value) {
    final fixed = value.toStringAsFixed(2);
    final parts = fixed.split('.');
    final integerPart = parts[0];
    final last3 = integerPart.length > 3
        ? integerPart.substring(integerPart.length - 3)
        : integerPart;
    final rest = integerPart.length > 3
        ? integerPart.substring(0, integerPart.length - 3)
        : '';

    final buffer = StringBuffer();
    for (int i = 0; i < rest.length; i++) {
      if (i > 0 && (rest.length - i) % 2 == 0) buffer.write(',');
      buffer.write(rest[i]);
    }

    final grouped = rest.isEmpty ? last3 : '${buffer.toString()},$last3';
    final decimals = parts[1] == '00' ? '' : '.${parts[1]}';
    return '₹$grouped$decimals';
  }

  String _formatDate(DateTime d) {
    return '${d.day} ${_months[d.month - 1]}, ${d.year}';
  }

  List<Expense> get _visibleExpenses {
    final list = _expenses.where((e) {
      final matchesFilter =
          _selectedFilter == 'All' ||
              (_selectedFilter == 'Others'
                  ? !['Food', 'Shopping', 'Travel'].contains(e.category)
                  : e.category == _selectedFilter);
      final matchesQuery = _query.trim().isEmpty ||
          e.title.toLowerCase().contains(_query.trim().toLowerCase());
      return matchesFilter && matchesQuery;
    }).toList();

    switch (_sortIndex) {
      case 1:
        list.sort((a, b) => a.date.compareTo(b.date));
        break;
      case 2:
        list.sort((a, b) => b.amount.compareTo(a.amount));
        break;
      case 3:
        list.sort((a, b) => a.amount.compareTo(b.amount));
        break;
      default:
        list.sort((a, b) => b.date.compareTo(a.date));
    }
    return list;
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------
  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) {
        _query = '';
        _searchController.clear();
      }
    });
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: 4,
                    width: 40,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Sort by',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                ...List.generate(_sortOptions.length, (i) {
                  final bool active = i == _sortIndex;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      _sortOptions[i],
                      style: TextStyle(
                        color: active
                            ? AppColors.deepPurple
                            : AppColors.primaryText,
                        fontWeight:
                        active ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    trailing: active
                        ? const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.deepPurple,
                    )
                        : null,
                    onTap: () {
                      setState(() => _sortIndex = i);
                      Navigator.pop(sheetContext);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  // Attractive delete confirmation dialog.
  void _confirmDelete(Expense expense) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final width = MediaQuery.of(dialogContext).size.width;

        return Dialog(
          backgroundColor: AppColors.white,
          elevation: 8,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          child: Padding(
            padding: EdgeInsets.all(width * 0.055),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Delete icon
                Container(
                  height: 72,
                  width: 72,
                  decoration: BoxDecoration(
                    color: AppColors.expenseRed.withOpacity(0.10),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.expenseRed,
                    size: 36,
                  ),
                ),

                const SizedBox(height: 20),

                // Title
                const Text(
                  'Delete Expense?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),

                const SizedBox(height: 10),

                // Description
                Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: AppColors.secondaryText,
                    ),
                    children: [
                      const TextSpan(
                        text: 'Are you sure you want to delete ',
                      ),
                      TextSpan(
                        text: '"${expense.title}"',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryText,
                        ),
                      ),
                      const TextSpan(
                        text: '? This action cannot be undone.',
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 26),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryText,
                            side: BorderSide(
                              color: AppColors.cardBorder,
                              width: 1.2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            _deleteExpense(expense);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.expenseRed,
                            foregroundColor: AppColors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Delete',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Delete expense and wait for Firestore confirmation.
  Future<void> _deleteExpense(Expense expense) async {
    final int index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index == -1) return;

    try {
      await context.read<ExpenseDataService>().removeAt(index);

      if (!mounted) return;

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${expense.title}" deleted.'),
          duration: const Duration(seconds: 4),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              try {
                await context
                    .read<ExpenseDataService>()
                    .insertAt(index, expense);
              } catch (e) {
                debugPrint('Error undoing expense deletion: $e');

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Could not restore expense. Please try again.',
                      ),
                    ),
                  );
                }
              }
            },
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error deleting expense: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not delete expense. Please try again.'),
          ),
        );
      }
    }
  }

  Future<void> _openDetails(Expense expense) async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => ExpenseDetailsScreen(expense: expense),
      ),
    );

    if (result == 'deleted' && mounted) {
      await _deleteExpense(expense);
    }
  }

  // Open AddExpenseScreen with existing expense data for editing.
  Future<void> _editExpense(Expense expense) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddExpenseScreen(expense: expense),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    context.watch<ExpenseDataService>();

    final screenSize = MediaQuery.of(context).size;
    final width = screenSize.width;
    final visible = _visibleExpenses;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(context, width, screenSize.height),
          Expanded(
            child: visible.isEmpty
                ? _buildEmptyState(width)
                : ListView.builder(
              padding: EdgeInsets.fromLTRB(
                width * 0.05,
                screenSize.height * 0.02,
                width * 0.05,
                screenSize.height * 0.02,
              ),
              itemCount: visible.length,
              itemBuilder: (context, i) {
                return _fadeSlide(
                  key: ValueKey('expense_${visible[i].id}'),
                  index: i,
                  child: GestureDetector(
                    onTap: () => _openDetails(visible[i]),
                    child: _expenseCard(context, visible[i]),
                  ),
                );
              },
            ),
          ),
        ],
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
  // Header + filter chips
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
                        child: _searching
                            ? TextField(
                          controller: _searchController,
                          autofocus: true,
                          onChanged: (v) => setState(() => _query = v),
                          cursorColor: AppColors.white,
                          style: const TextStyle(
                            color: AppColors.whiteText,
                            fontSize: 15,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search expenses...',
                            hintStyle: TextStyle(
                              color: AppColors.whiteText.withOpacity(0.6),
                            ),
                            filled: true,
                            fillColor:
                            AppColors.white.withOpacity(0.15),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        )
                            : Text(
                          'All Expenses',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize:
                            (width * 0.052).clamp(18.0, 23.0),
                            fontWeight: FontWeight.bold,
                            color: AppColors.whiteText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _headerButton(
                        _searching
                            ? Icons.close_rounded
                            : Icons.search_rounded,
                        _toggleSearch,
                      ),
                      const SizedBox(width: 8),
                      _headerButton(
                        Icons.filter_list_rounded,
                        _showSortSheet,
                      ),
                    ],
                  ),

                  SizedBox(height: height * 0.02),

                  // Filter chips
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
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _filters.map((f) {
                          final bool active = f == _selectedFilter;
                          return Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedFilter = f),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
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
                                child: Text(
                                  f,
                                  style: TextStyle(
                                    fontSize:
                                    (width * 0.033).clamp(11.0, 14.0),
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
                          );
                        }).toList(),
                      ),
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

  Widget _headerButton(IconData icon, VoidCallback onPressed) {
    return IconButton(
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
      onPressed: onPressed,
      icon: Icon(
        icon,
        color: AppColors.white,
        size: 24,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Expense card
  // ---------------------------------------------------------------------------
  Widget _expenseCard(BuildContext context, Expense e) {
    final width = MediaQuery.of(context).size.width;
    final Color color = _colorFor(e.category);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.035,
        vertical: width * 0.03,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Category icon
          Container(
            height: width * 0.125,
            width: width * 0.125,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withOpacity(0.22),
                  color.withOpacity(0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              e.icon,
              color: color,
              size: width * 0.065,
            ),
          ),
          SizedBox(width: width * 0.035),

          // Title, amount, date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: width * 0.037,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _inr(e.amount),
                  style: TextStyle(
                    fontSize: width * 0.038,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepPurple,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatDate(e.date),
                  style: TextStyle(
                    fontSize: width * 0.029,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),

          // Edit + Delete
          _actionButton(
            icon: Icons.edit_rounded,
            color: AppColors.deepPurple,
            onTap: () => _editExpense(e),
          ),
          const SizedBox(width: 8),
          _actionButton(
            icon: Icons.delete_rounded,
            color: AppColors.expenseRed,
            onTap: () => _confirmDelete(e),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color.withOpacity(0.10),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: 36,
          width: 36,
          child: Icon(
            icon,
            color: color,
            size: 19,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Empty state
  // ---------------------------------------------------------------------------
  Widget _buildEmptyState(double width) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: width * 0.22,
            width: width * 0.22,
            decoration: const BoxDecoration(
              color: AppColors.lightPurple,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              color: AppColors.deepPurple,
              size: width * 0.11,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No expenses found',
            style: TextStyle(
              fontSize: width * 0.042,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try a different filter or search.',
            style: TextStyle(
              fontSize: width * 0.032,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  // Fade + slide-up entrance animation
  Widget _fadeSlide({Key? key, required Widget child, int index = 0}) {
    final int step = index > 6 ? 6 : index;
    return TweenAnimationBuilder<double>(
      key: key,
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + (step * 70)),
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
