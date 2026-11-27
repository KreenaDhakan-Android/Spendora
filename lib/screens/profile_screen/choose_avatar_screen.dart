
import 'package:flutter/material.dart';
import 'package:spendora/utils/app_colors.dart';
import 'package:spendora/services/avatar_service.dart';

class ChooseAvatarScreen extends StatefulWidget {
  const ChooseAvatarScreen({super.key});

  @override
  State<ChooseAvatarScreen> createState() =>
      _ChooseAvatarScreenState();
}

class _ChooseAvatarScreenState extends State<ChooseAvatarScreen> {
  String? selectedAvatar;
  bool isLoading = false;

  final List<Map<String, String>> avatars = [
    {
      'id': 'male_01',
      'image': 'assets/images/avatars/male/male_1.png',
    },
    {
      'id': 'male_02',
      'image': 'assets/images/avatars/male/male_2.png',
    },
    {
      'id': 'male_03',
      'image': 'assets/images/avatars/male/male_3.png',
    },
    {
      'id': 'male_04',
      'image': 'assets/images/avatars/male/male_4.png',
    },
    {
      'id': 'female_01',
      'image': 'assets/images/avatars/female/female_1.png',
    },
    {
      'id': 'female_02',
      'image': 'assets/images/avatars/female/female_2.png',
    },
    {
      'id': 'female_03',
      'image': 'assets/images/avatars/female/female_3.png',
    },
    {
      'id': 'female_04',
      'image': 'assets/images/avatars/female/female_4.png',
    },
  ];

  @override
  void initState() {
    super.initState();
    loadSelectedAvatar();
  }

  Future<void> loadSelectedAvatar() async {
    try {
      final avatar = await AvatarService.getSelectedAvatar();

      if (!mounted) return;

      setState(() {
        selectedAvatar = avatar;
      });
    } catch (e) {
      debugPrint('Error loading avatar: $e');
    }
  }

  Future<void> saveAvatar() async {
    if (selectedAvatar == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an avatar first'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await AvatarService.saveAvatar(selectedAvatar!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Avatar updated successfully!'),
        ),
      );

      Navigator.pop(context, selectedAvatar);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save avatar: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldBackground,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Choose Avatar',
          style: TextStyle(
            color: AppColors.primaryText,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(
          color: AppColors.primaryText,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.05,
            vertical: 12,
          ),
          child: Column(
            children: [
              const Text(
                'Choose an avatar that represents you!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: GridView.builder(
                  itemCount: avatars.length,
                  gridDelegate:
                  SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: size.width < 400 ? 2 : 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 20,
                    childAspectRatio: 0.85,
                  ),
                  itemBuilder: (context, index) {
                    final avatar = avatars[index];
                    final isSelected =
                        selectedAvatar == avatar['id'];

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedAvatar = avatar['id'];
                        });
                      },
                      child: Column(
                        children: [
                          Expanded(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: double.infinity,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryPurple
                                      : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: ClipOval(
                                    child: Image.asset(
                                      avatar['image']!,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: double.infinity,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.primaryPurple,
                              size: 22,
                            )
                          else
                            const SizedBox(height: 22),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: isLoading ? null : saveAvatar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPurple,
                    foregroundColor: AppColors.whiteText,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: isLoading
                      ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      color: AppColors.whiteText,
                      strokeWidth: 2,
                    ),
                  )
                      : const Text(
                    'Save Avatar',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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
}
