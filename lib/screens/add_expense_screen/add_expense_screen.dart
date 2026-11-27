
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import 'package:spendora/utils/app_colors.dart';
import 'package:spendora/models/expense_model.dart';
import 'package:spendora/services/expense_data_service.dart';

class ExpenseCategory {
  final String name;
  final IconData icon;
  final Color color;
  final String? iconKey;
  final String? colorKey;

  const ExpenseCategory(
      this.name,
      this.icon,
      this.color, {
        this.iconKey,
        this.colorKey,
      });
}

const List<ExpenseCategory> kExpenseCategories = [
  ExpenseCategory('Food', Icons.restaurant_rounded, AppColors.foodColor),
  ExpenseCategory(
    'Shopping',
    Icons.shopping_bag_rounded,
    AppColors.shoppingColor,
  ),
  ExpenseCategory('Travel', Icons.flight_rounded, AppColors.travelColor),
  ExpenseCategory('Bills', Icons.receipt_long_rounded, AppColors.billsColor),
  ExpenseCategory(
    'Entertainment',
    Icons.movie_rounded,
    AppColors.entertainmentColor,
  ),
  ExpenseCategory('Other', Icons.category_rounded, AppColors.otherColor),
];

const Map<String, IconData> _categoryIcons = {
  'restaurant': Icons.restaurant_rounded,
  'shopping': Icons.shopping_bag_rounded,
  'flight': Icons.flight_rounded,
  'receipt': Icons.receipt_long_rounded,
  'movie': Icons.movie_rounded,
  'category': Icons.category_rounded,
  'home': Icons.home_rounded,
  'health': Icons.medical_services_rounded,
  'education': Icons.school_rounded,
  'pets': Icons.pets_rounded,
  'fitness': Icons.fitness_center_rounded,
  'gift': Icons.card_giftcard_rounded,
  'car': Icons.directions_car_rounded,
  'phone': Icons.phone_android_rounded,
  'coffee': Icons.local_cafe_rounded,
  'work': Icons.work_rounded,
};

const Map<String, Color> _categoryColors = {
  'food': AppColors.foodColor,
  'shopping': AppColors.shoppingColor,
  'travel': AppColors.travelColor,
  'bills': AppColors.billsColor,
  'entertainment': AppColors.entertainmentColor,
  'other': AppColors.otherColor,
  'purple': AppColors.primaryPurple,
  'deepPurple': AppColors.deepPurple,
  'red': AppColors.expenseRed,
  'green': AppColors.incomeGreen,
  'blue': AppColors.buttonPrimary,
};

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  static const String currencySymbol = '₹';

  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  List<ExpenseCategory> _categories = List.from(kExpenseCategories);
  ExpenseCategory? _selectedCategory;

  DateTime _selectedDate = DateTime.now();
  File? _receiptImage;
  bool _isLoadingCategories = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _initializeEditData();
    _loadCustomCategories();
  }

  // Prefill the form when an existing expense is being edited.
  void _initializeEditData() {
    final expense = widget.expense;

    if (expense == null) return;

    _amountController.text = expense.amount.toString();
    _titleController.text = expense.title;
    _noteController.text = expense.notes;
    _selectedDate = expense.date;

    final receiptPath = expense.receiptImage;

    if (receiptPath != null && receiptPath.isNotEmpty) {
      final receiptFile = File(receiptPath);

      if (receiptFile.existsSync()) {
        _receiptImage = receiptFile;
      }
    }
  }

  // Match the saved category after built-in and custom categories load.
  void _selectExistingCategory() {
    final expense = widget.expense;

    if (expense == null) return;

    final categoryName = expense.category.toLowerCase() == 'others'
        ? 'other'
        : expense.category.toLowerCase();

    for (final category in _categories) {
      if (category.name.toLowerCase() == categoryName) {
        _selectedCategory = category;
        return;
      }
    }

    final fallbackCategory = ExpenseCategory(
      expense.category,
      expense.icon,
      AppColors.otherColor,
    );

    _categories.add(fallbackCategory);
    _selectedCategory = fallbackCategory;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  CollectionReference<Map<String, dynamic>>? get _categoryCollection {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return null;

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('expense_categories');
  }

  Future<void> _loadCustomCategories() async {
    try {
      final collection = _categoryCollection;

      if (collection == null) {
        if (mounted) {
          setState(() {
            _selectExistingCategory();
            _isLoadingCategories = false;
          });
        }
        return;
      }

      final snapshot = await collection.get();

      final customCategories = snapshot.docs.map((doc) {
        final data = doc.data();

        final iconKey = data['iconKey'] as String? ?? 'category';
        final colorKey = data['colorKey'] as String? ?? 'purple';

        return ExpenseCategory(
          data['name'] as String? ?? 'Custom',
          _categoryIcons[iconKey] ?? Icons.category_rounded,
          _categoryColors[colorKey] ?? AppColors.primaryPurple,
          iconKey: iconKey,
          colorKey: colorKey,
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        _categories = [...kExpenseCategories, ...customCategories];
        _selectExistingCategory();
        _isLoadingCategories = false;
      });
    } catch (e) {
      debugPrint('Error loading custom categories: $e');

      if (mounted) {
        setState(() {
          _selectExistingCategory();
          _isLoadingCategories = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Unable to load custom categories'),
            backgroundColor: AppColors.expenseRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _showAddCategoryDialog() async {
    final collection = _categoryCollection;

    if (collection == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to create custom categories'),
        ),
      );
      return;
    }

    final nameController = TextEditingController();
    String selectedIconKey = 'category';
    String selectedColorKey = 'purple';
    bool isSaving = false;
    String? errorText;

    final result = await showDialog<ExpenseCategory>(
      context: context,
      barrierDismissible: !isSaving,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              backgroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Create Category',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Category Name',
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        hintText: 'e.g. Healthcare',
                        filled: true,
                        fillColor: AppColors.scaffoldBackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.fieldBorder,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.fieldBorder,
                          ),
                        ),
                      ),
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 7),
                      Text(
                        errorText!,
                        style: const TextStyle(
                          color: AppColors.expenseRed,
                          fontSize: 11,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    const Text(
                      'Choose Icon',
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      children: _categoryIcons.entries.map((entry) {
                        final isSelected = selectedIconKey == entry.key;
                        final color = _categoryColors[selectedColorKey]!;

                        return InkWell(
                          onTap: () {
                            dialogSetState(() {
                              selectedIconKey = entry.key;
                            });
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 42,
                            width: 42,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color.withOpacity(0.18)
                                  : AppColors.lightCardBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? color
                                    : AppColors.cardBorder,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Icon(
                              entry.value,
                              color: isSelected
                                  ? color
                                  : AppColors.secondaryText,
                              size: 21,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Choose Color',
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: _categoryColors.entries.map((entry) {
                        final isSelected = selectedColorKey == entry.key;

                        return InkWell(
                          onTap: () {
                            dialogSetState(() {
                              selectedColorKey = entry.key;
                            });
                          },
                          borderRadius: BorderRadius.circular(30),
                          child: Container(
                            height: 34,
                            width: 34,
                            decoration: BoxDecoration(
                              color: entry.value,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryText
                                    : AppColors.transparent,
                                width: 2.5,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(
                              Icons.check_rounded,
                              color: AppColors.white,
                              size: 19,
                            )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.lightCardBackground,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 38,
                            width: 38,
                            decoration: BoxDecoration(
                              color: _categoryColors[selectedColorKey]!
                                  .withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _categoryIcons[selectedIconKey],
                              color: _categoryColors[selectedColorKey],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              nameController.text.trim().isEmpty
                                  ? 'Category Preview'
                                  : nameController.text.trim(),
                              style: const TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepPurple,
                    foregroundColor: AppColors.whiteText,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                    final name = nameController.text.trim();

                    if (name.isEmpty) {
                      dialogSetState(() {
                        errorText = 'Please enter a category name';
                      });
                      return;
                    }

                    final alreadyExists = _categories.any(
                          (category) =>
                      category.name.toLowerCase() ==
                          name.toLowerCase(),
                    );

                    if (alreadyExists) {
                      dialogSetState(() {
                        errorText = 'This category already exists';
                      });
                      return;
                    }

                    dialogSetState(() {
                      isSaving = true;
                      errorText = null;
                    });

                    try {
                      final doc = await collection.add({
                        'name': name,
                        'iconKey': selectedIconKey,
                        'colorKey': selectedColorKey,
                        'createdAt': FieldValue.serverTimestamp(),
                      });

                      final category = ExpenseCategory(
                        name,
                        _categoryIcons[selectedIconKey]!,
                        _categoryColors[selectedColorKey]!,
                        iconKey: selectedIconKey,
                        colorKey: selectedColorKey,
                      );

                      debugPrint('Custom category saved: ${doc.id}');

                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext, category);
                      }
                    } catch (e) {
                      debugPrint('Error saving category: $e');

                      dialogSetState(() {
                        isSaving = false;
                        errorText = 'Unable to save category. Try again.';
                      });
                    }
                  },
                  child: isSaving
                      ? const SizedBox(
                    height: 17,
                    width: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                      : const Text('Save Category'),
                ),
              ],
            );
          },
        );
      },
    );

    // Do not dispose nameController here.
    // The dialog's TextField may still be completing its teardown.

    if (result != null && mounted) {
      setState(() {
        _categories.add(result);
        _selectedCategory = result;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Custom category created successfully'),
          backgroundColor: AppColors.incomeGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    const months = [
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

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.darkPurple,
              onPrimary: AppColors.whiteText,
              surface: AppColors.white,
              onSurface: AppColors.primaryText,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickReceiptImage(ImageSource source) async {
    try {
      final XFile? pickedImage = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (pickedImage != null) {
        if (!mounted) return;

        setState(() {
          _receiptImage = File(pickedImage.path);
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Unable to select receipt image'),
          backgroundColor: AppColors.expenseRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 4,
                width: 38,
                decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Add Receipt Image',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _imageSourceOption(
                      icon: Icons.camera_alt_rounded,
                      title: 'Camera',
                      onTap: () {
                        Navigator.pop(context);
                        _pickReceiptImage(ImageSource.camera);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _imageSourceOption(
                      icon: Icons.photo_library_rounded,
                      title: 'Gallery',
                      onTap: () {
                        Navigator.pop(context);
                        _pickReceiptImage(ImageSource.gallery);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _imageSourceOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.lightCardBackground,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(
            children: [
              Icon(icon, color: AppColors.deepPurple, size: 27),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Receipt Image',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.lightCardBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'OPTIONAL',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_receiptImage == null)
          Material(
            color: AppColors.scaffoldBackground,
            borderRadius: BorderRadius.circular(13),
            child: InkWell(
              onTap: _showImageSourceSheet,
              borderRadius: BorderRadius.circular(13),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 19),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: AppColors.fieldBorder, width: 1),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.cloud_upload_outlined,
                      color: AppColors.primaryPurple,
                      size: 29,
                    ),
                    SizedBox(height: 7),
                    Text(
                      'Add receipt or bill image',
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Choose from gallery or take a photo',
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.lightCardBackground,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: AppColors.fieldBorder),
              ),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Center(
                      child: Image.file(
                        _receiptImage!,
                        width: double.infinity,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const SizedBox(
                            height: 180,
                            child: Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                color: AppColors.secondaryText,
                                size: 40,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Row(
                      children: [
                        _receiptImageActionButton(
                          icon: Icons.edit_rounded,
                          tooltip: 'Change image',
                          onTap: _showImageSourceSheet,
                        ),
                        const SizedBox(width: 8),
                        _receiptImageActionButton(
                          icon: Icons.delete_outline_rounded,
                          tooltip: 'Remove image',
                          onTap: () {
                            setState(() {
                              _receiptImage = null;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _receiptImageActionButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.white.withOpacity(0.95),
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          height: 36,
          width: 36,
          child: Tooltip(
            message: tooltip,
            child: Icon(
              icon,
              color: icon == Icons.delete_outline_rounded
                  ? AppColors.expenseRed
                  : AppColors.deepPurple,
              size: 19,
            ),
          ),
        ),
      ),
    );
  }

  // Save expense to Firestore before showing success or navigating back.
  Future<void> _submit() async {
    if (_isSaving) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select an expense category'),
          backgroundColor: AppColors.expenseRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    final selectedCategory = _selectedCategory!;
    final amount = double.parse(_amountController.text.trim());

    final expenseData = {
      'amount': amount,
      'title': _titleController.text.trim(),
      'category': selectedCategory.name,
      'date': _selectedDate,
      'note': _noteController.text.trim(),
      'receiptImage': _receiptImage?.path,
    };

    final expense = Expense(
      id: widget.expense?.id ?? DateTime.now().microsecondsSinceEpoch,
      amount: amount,
      title: _titleController.text.trim(),
      category: selectedCategory.name == 'Other'
          ? 'Others'
          : selectedCategory.name,
      date: _selectedDate,
      icon: selectedCategory.icon,
      notes: _noteController.text.trim(),
      receiptImage: _receiptImage?.path,
    );

    setState(() {
      _isSaving = true;
    });

    try {
      // Access the existing ExpenseDataService through Provider.
      final expenseService = context.read<ExpenseDataService>();

      if (widget.expense == null) {
        await expenseService.addExpense(expense);
      } else {
        await expenseService.updateExpense(expense);
      }

      debugPrint(
        widget.expense == null
            ? 'Expense added: $expenseData'
            : 'Expense updated: $expenseData',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.expense == null
                ? 'Expense added successfully'
                : 'Expense updated successfully',
          ),
          backgroundColor: AppColors.incomeGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );

      Navigator.pop(context, widget.expense == null ? expenseData : expense);
    } catch (e) {
      debugPrint('Error saving expense: $e');

      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.expense == null
                ? 'Unable to save expense. Please try again.'
                : 'Unable to update expense. Please try again.',
          ),
          backgroundColor: AppColors.expenseRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  InputDecoration _inputDecoration({
    required String hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.scaffoldBackground,
      hintStyle: const TextStyle(color: AppColors.hintText, fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      isDense: true,
      border: border(AppColors.fieldBorder),
      enabledBorder: border(AppColors.fieldBorder),
      focusedBorder: border(AppColors.buttonPrimary, 1.5),
      errorBorder: border(AppColors.expenseRed),
      focusedErrorBorder: border(AppColors.expenseRed, 1.5),
    );
  }

  Widget _sectionHeading(String title, String subtitle, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            height: 35,
            width: 35,
            decoration: BoxDecoration(
              color: AppColors.lightPurple,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: AppColors.deepPurple, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildHeader(double width) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.darkPurple,
            AppColors.deepPurple,
            AppColors.primaryPurple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -35,
              top: -30,
              child: Container(
                height: 130,
                width: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white.withOpacity(0.07),
                ),
              ),
            ),
            Positioned(
              right: 40,
              bottom: -45,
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
                width * 0.055,
                45,
                width * 0.055,
                23,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Material(
                        color: AppColors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => Navigator.pop(context),
                          child: const SizedBox(
                            height: 39,
                            width: 39,
                            child: Icon(
                              Icons.arrow_back_rounded,
                              color: AppColors.whiteText,
                              size: 21,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              widget.expense == null
                                  ? Icons.edit_note_rounded
                                  : Icons.edit_rounded,
                              color: AppColors.whiteText,
                              size: 16,
                            ),
                            SizedBox(width: 5),
                            Text(
                              widget.expense == null
                                  ? 'NEW ENTRY'
                                  : 'EDIT ENTRY',
                              style: TextStyle(
                                color: AppColors.whiteText,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 21),
                  Text(
                    widget.expense == null ? 'Add New Expense' : 'Edit Expense',
                    style: TextStyle(
                      color: AppColors.whiteText,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Keep track of where your money goes.',
                    style: TextStyle(
                      color: AppColors.whiteText.withOpacity(0.78),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 15,
                        color: AppColors.white.withOpacity(0.85),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Every expense tells a story.',
                        style: TextStyle(
                          color: AppColors.white.withOpacity(0.85),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountCard(double width) {
    const amountFontSize = 13.0;

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'How much did you spend?',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.lightPurple,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'INR (₹)',
                  style: TextStyle(
                    color: AppColors.deepPurple,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.lightCardBackground,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  currencySymbol,
                  style: TextStyle(
                    color: AppColors.deepPurple,
                    fontSize: amountFontSize,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ],
                    cursorColor: AppColors.deepPurple,
                    style: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: amountFontSize,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: const InputDecoration(
                      hintText: '0.00',
                      hintStyle: TextStyle(
                        color: AppColors.lightText,
                        fontSize: amountFontSize,
                        fontWeight: FontWeight.w600,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      errorStyle: TextStyle(
                        color: AppColors.expenseRed,
                        fontSize: 11,
                      ),
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter an amount';
                      }

                      final amount = double.tryParse(value.trim());

                      if (amount == null || amount <= 0) {
                        return 'Enter an amount greater than 0';
                      }

                      return null;
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          const Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: AppColors.secondaryText,
              ),
              SizedBox(width: 6),
              Text(
                'Enter the total amount of your expense.',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(
            'Choose Category',
            'What did you spend money on?',
            Icons.grid_view_rounded,
          ),
          DropdownButtonFormField<ExpenseCategory>(
            value: _selectedCategory,
            isExpanded: true,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.deepPurple,
            ),
            decoration: _inputDecoration(
              hint: _isLoadingCategories
                  ? 'Loading categories...'
                  : 'Select expense category',
              prefixIcon: const Icon(
                Icons.category_rounded,
                color: AppColors.primaryPurple,
                size: 19,
              ),
            ),
            borderRadius: BorderRadius.circular(14),
            dropdownColor: AppColors.white,
            selectedItemBuilder: (context) {
              return _categories.map((category) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      Icon(category.icon, color: category.color, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        category.name,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList();
            },
            items: _categories.map((category) {
              return DropdownMenuItem<ExpenseCategory>(
                value: category,
                child: Row(
                  children: [
                    Container(
                      height: 29,
                      width: 29,
                      decoration: BoxDecoration(
                        color: category.color.withOpacity(0.13),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        category.icon,
                        color: category.color,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      category.name,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: _isLoadingCategories
                ? null
                : (value) {
              setState(() {
                _selectedCategory = value;
              });
            },
            validator: (value) {
              if (value == null) {
                return 'Please select a category';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _showAddCategoryDialog,
              icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
              label: const Text('Create Custom Category'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.deepPurple,
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(
            'Expense Details',
            'Add a few details about this expense.',
            Icons.receipt_long_rounded,
          ),
          const Text(
            'Expense Title',
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 7),
          TextFormField(
            controller: _titleController,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            style: const TextStyle(color: AppColors.primaryText, fontSize: 13),
            decoration: _inputDecoration(
              hint: 'e.g. Lunch with friends',
              prefixIcon: const Icon(
                Icons.edit_rounded,
                color: AppColors.primaryPurple,
                size: 19,
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a title';
              }
              return null;
            },
          ),
          const SizedBox(height: 15),
          const Text(
            'Expense Date',
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 7),
          Material(
            color: AppColors.scaffoldBackground,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.fieldBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      color: AppColors.primaryPurple,
                      size: 19,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _formatDate(_selectedDate),
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.deepPurple,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Note',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.lightCardBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'OPTIONAL',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          TextFormField(
            controller: _noteController,
            maxLines: 2,
            maxLength: 200,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(color: AppColors.primaryText, fontSize: 13),
            decoration:
            _inputDecoration(
              hint: 'Anything you want to remember...',
              prefixIcon: const Padding(
                padding: EdgeInsets.only(bottom: 25),
                child: Icon(
                  Icons.notes_rounded,
                  color: AppColors.primaryPurple,
                  size: 19,
                ),
              ),
            ).copyWith(
              alignLabelWithHint: true,
              counterStyle: const TextStyle(
                color: AppColors.lightText,
                fontSize: 10,
              ),
            ),
          ),
          const SizedBox(height: 15),
          _buildReceiptImageSection(),
        ],
      ),
    );
  }

  Widget _buildAddButton(double width) {
    return Container(
      width: double.infinity,
      height: 51,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryPurple, AppColors.darkPurple],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepPurple.withOpacity(0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: AppColors.transparent,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: _isSaving ? null : _submit,
          borderRadius: BorderRadius.circular(15),
          splashColor: AppColors.white.withOpacity(0.2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isSaving)
                const SizedBox(
                  height: 19,
                  width: 19,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.whiteText,
                  ),
                )
              else
                Icon(
                  widget.expense == null
                      ? Icons.add_rounded
                      : Icons.edit_rounded,
                  color: AppColors.whiteText,
                  size: 22,
                ),
              const SizedBox(width: 8),
              Text(
                _isSaving
                    ? (widget.expense == null
                    ? 'Saving Expense...'
                    : 'Updating Expense...')
                    : (widget.expense == null
                    ? 'Add Expense'
                    : 'Update Expense'),
                style: const TextStyle(
                  color: AppColors.whiteText,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              if (!_isSaving) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.whiteText,
                  size: 17,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final width = screenSize.width;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        top: false,
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(width),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    width * 0.05,
                    17,
                    width * 0.05,
                    24,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAmountCard(width),
                        SizedBox(height: screenSize.height * 0.016),
                        _buildCategoryCard(),
                        SizedBox(height: screenSize.height * 0.016),
                        _buildDetailsCard(),
                        SizedBox(height: screenSize.height * 0.022),
                        _buildAddButton(width),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
