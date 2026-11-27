
import 'package:flutter/material.dart';
import 'package:spendora/utils/app_colors.dart';
import 'package:spendora/screens/help_support_screen/support_form_screen.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final TextEditingController _searchController = TextEditingController();

  int? _expandedIndex;
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Expenses',
    'Budget',
    'Analytics',
    'Notifications',
    'Account',
  ];

  final List<Map<String, String>> _faqs = [
    {
      'category': 'Expenses',
      'question': 'How can I add a new expense?',
      'answer':
      'Open the expense section in Spendora and tap the Add Expense button. Enter the expense title, amount, category and date, then save it.',
    },
    {
      'category': 'Expenses',
      'question': 'Can I edit or delete an expense?',
      'answer':
      'Yes. Open the expense details and use the available edit or delete option to update or remove an expense.',
    },
    {
      'category': 'Expenses',
      'question': 'Where can I see my previous expenses?',
      'answer':
      'You can view your recorded expenses from the expense list and use the available filters to find expenses from a particular period.',
    },
    {
      'category': 'Budget',
      'question': 'How can I manage my monthly budget?',
      'answer':
      'Open the budget section and set your monthly budget amount. Spendora can help you track your spending against that budget.',
    },
    {
      'category': 'Budget',
      'question': 'When do I receive budget notifications?',
      'answer':
      'Spendora can notify you when your monthly spending reaches important budget thresholds, including 80%, 90% and 100%.',
    },
    {
      'category': 'Analytics',
      'question': 'How can I check my monthly spending?',
      'answer':
      'Open the Analytics section to view your expense summaries, spending trends and category-wise expense information.',
    },
    {
      'category': 'Analytics',
      'question': 'Why is my analytics data not showing?',
      'answer':
      'Check whether you have added expenses for the selected period. Also make sure your internet connection is working and try opening the screen again.',
    },
    {
      'category': 'Notifications',
      'question': 'How do I mark a notification as read?',
      'answer':
      'Open the Notifications screen and tap an unread notification. You can also use the Mark All as Read option.',
    },
    {
      'category': 'Notifications',
      'question': 'Why is the notification dot showing?',
      'answer':
      'The notification dot appears when you have unread notifications. It disappears automatically when all notifications are marked as read.',
    },
    {
      'category': 'Account',
      'question': 'Are my expenses saved?',
      'answer':
      'Your Spendora expense data is stored in your account using Firebase. Make sure you are signed in to the correct account to access your data.',
    },
    {
      'category': 'Account',
      'question': 'What should I do if I cannot access my account?',
      'answer':
      'Check your internet connection and verify your login details. If the problem continues, contact the support team.',
    },
  ];

  List<Map<String, String>> get _filteredFaqs {
    final query = _searchController.text.trim().toLowerCase();

    return _faqs.where((faq) {
      final matchesCategory =
          _selectedCategory == 'All' ||
              faq['category'] == _selectedCategory;

      final matchesSearch =
          query.isEmpty ||
              faq['question']!.toLowerCase().contains(query) ||
              faq['answer']!.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSupportForm(String type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SupportFormScreen(type: type),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final isTablet = width >= 600;

    final horizontalPadding = width * 0.055;
    final titleSize = (width * 0.065).clamp(22.0, 30.0);
    final subtitleSize = (width * 0.034).clamp(12.0, 15.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 750),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 18,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopBar(),

                    SizedBox(height: size.height * 0.025),

                    _buildHeader(titleSize, subtitleSize),

                    SizedBox(height: size.height * 0.025),

                    _buildSearchBar(),

                    SizedBox(height: size.height * 0.025),

                    _buildCategorySection(),

                    SizedBox(height: size.height * 0.025),

                    _buildFaqHeader(),

                    const SizedBox(height: 14),

                    if (_filteredFaqs.isEmpty)
                      _buildEmptyState()
                    else
                      _buildFaqList(isTablet),

                    SizedBox(height: size.height * 0.03),

                    _buildSupportCard(),

                    SizedBox(height: size.height * 0.025),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.deepPurple,
              size: 21,
            ),
          ),
        ),

        const Spacer(),

        Text(
          'HELP & SUPPORT',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.3,
            color: AppColors.secondaryText,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(double titleSize, double subtitleSize) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.deepPurple,
            AppColors.darkPurple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How can we help?',
                  style: TextStyle(
                    fontSize: titleSize,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ),

                const SizedBox(height: 9),

                Text(
                  'Find answers to your questions and learn how to use Spendora.',
                  style: TextStyle(
                    fontSize: subtitleSize,
                    height: 1.5,
                    color: AppColors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          Container(
            height: 65,
            width: 65,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: AppColors.white,
              size: 37,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) {
          setState(() {
            _expandedIndex = null;
          });
        },
        style: const TextStyle(
          fontSize: 14,
          color: AppColors.primaryText,
        ),
        decoration: InputDecoration(
          hintText: 'Search for help...',
          hintStyle: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.deepPurple,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
            onPressed: () {
              setState(() {
                _searchController.clear();
                _expandedIndex = null;
              });
            },
            icon: const Icon(
              Icons.close_rounded,
              color: AppColors.secondaryText,
            ),
          )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 17,
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Browse by category',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryText,
          ),
        ),

        const SizedBox(height: 13),

        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 9),
            itemBuilder: (context, index) {
              final category = _categories[index];
              final isSelected = _selectedCategory == category;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategory = category;
                    _expandedIndex = null;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 17,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.deepPurple
                        : AppColors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.deepPurple
                          : AppColors.cardBorder,
                    ),
                  ),
                  child: Text(
                    category,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? AppColors.white
                          : AppColors.secondaryText,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFaqHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Frequently asked questions',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
        ),

        Text(
          '${_filteredFaqs.length} results',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.secondaryText,
          ),
        ),
      ],
    );
  }

  Widget _buildFaqList(bool isTablet) {
    return Column(
      children: List.generate(_filteredFaqs.length, (index) {
        final faq = _filteredFaqs[index];
        final isExpanded = _expandedIndex == index;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isExpanded
                  ? AppColors.lightPurple
                  : AppColors.cardBorder,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 9,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              setState(() {
                _expandedIndex = isExpanded ? null : index;
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        height: 34,
                        width: 34,
                        decoration: BoxDecoration(
                          color: AppColors.lightPurple.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.help_outline_rounded,
                          color: AppColors.deepPurple,
                          size: 19,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          faq['question']!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryText,
                            height: 1.4,
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.deepPurple,
                          size: 23,
                        ),
                      ),
                    ],
                  ),

                  AnimatedCrossFade(
                    firstChild: const SizedBox(width: double.infinity),
                    secondChild: Padding(
                      padding: const EdgeInsets.only(
                        top: 15,
                        left: 46,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 1,
                            color: AppColors.divider,
                          ),

                          const SizedBox(height: 12),

                          Text(
                            faq['answer']!,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.7,
                              color: AppColors.secondaryText,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lightPurple.withValues(
                                alpha: 0.35,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              faq['category']!,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepPurple,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    crossFadeState: isExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 250),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 35,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Container(
            height: 65,
            width: 65,
            decoration: BoxDecoration(
              color: AppColors.lightPurple.withValues(alpha: 0.4),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: AppColors.deepPurple,
              size: 30,
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            'No results found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Try searching with a different keyword or category.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // Still need help section

  Widget _buildSupportCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 55,
            width: 55,
            decoration: BoxDecoration(
              color: AppColors.lightPurple.withValues(alpha: 0.4),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.headset_mic_rounded,
              color: AppColors.deepPurple,
              size: 27,
            ),
          ),

          const SizedBox(height: 14),

          const Text(
            'Still need help?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'If you could not find the answer you were looking for, '
                'get in touch with our support team.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 1.6,
              color: AppColors.secondaryText,
            ),
          ),

          const SizedBox(height: 20),

          _buildSupportOption(
            icon: Icons.report_problem_outlined,
            title: 'Report a Problem',
            subtitle: 'Report bugs or technical issues',
            onTap: () => _openSupportForm('problem'),
          ),

          const SizedBox(height: 12),

          _buildSupportOption(
            icon: Icons.lightbulb_outline_rounded,
            title: 'Send Feedback',
            subtitle: 'Share your ideas and suggestions',
            onTap: () => _openSupportForm('feedback'),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: AppColors.lightPurple.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: AppColors.cardBorder,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: AppColors.deepPurple,
                size: 21,
              ),
            ),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryText,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.deepPurple,
              size: 15,
            ),
          ],
        ),
      ),
    );
  }
}
