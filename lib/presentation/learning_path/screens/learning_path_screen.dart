import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/datasources/local/auth_local_datasource.dart';
import '../../../data/datasources/local/progress_local_datasource.dart';
import '../../../domain/entities/lesson.dart';
import '../../../injection.dart';
import '../bloc/learning_path_bloc.dart';
import '../bloc/learning_path_event.dart';
import '../bloc/learning_path_state.dart';
import '../widgets/lesson_node.dart';
import '../widgets/lesson_popup.dart';
import '../widgets/stats_bar.dart';
import '../../reward/screens/rive_reward_screen.dart';

class LearningPathScreen extends StatefulWidget {
  const LearningPathScreen({super.key});

  @override
  State<LearningPathScreen> createState() => _LearningPathScreenState();
}

class _LearningPathScreenState extends State<LearningPathScreen> {
  String? _selectedLessonId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: SafeArea(
        child: BlocBuilder<LearningPathBloc, LearningPathState>(
          builder: (context, state) {
            if (state is LearningPathLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryGreen),
              );
            }

            if (state is LearningPathError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.message,
                        style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context
                          .read<LearningPathBloc>()
                          .add(LearningPathLoadRequested()),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (state is LearningPathLoaded) {
              return Column(
                children: [
                  StatsBar(totalXp: state.progress.totalXp),
                  Expanded(child: _buildPath(context, state)),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildPath(BuildContext context, LearningPathLoaded state) {
    final allLessons = <Lesson>[];
    for (final level in state.levels) {
      allLessons.addAll(level.lessons);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 40),
      child: Column(
        children: [
          if (state.levels.isNotEmpty)
            _buildSectionHeader(
              state.levels.first.title,
              state.levels.first.subtitle,
              0,
            ),
          const SizedBox(height: 20),
          for (int i = 0; i < allLessons.length; i++) ...[
            _buildLessonRow(context, allLessons[i], i, i),
            if ((i + 1) % 2 == 0 && i < allLessons.length - 1)
              _buildRewardChestRow(
                context,
                i,
                _areAllCompleted(allLessons, i - 1, i),
                state.progress.claimedRewardIds,
              ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  bool _areAllCompleted(List<Lesson> lessons, int fromIndex, int toIndex) {
    for (int i = fromIndex; i <= toIndex && i < lessons.length; i++) {
      if (i < 0) continue;
      debugPrint('>>> _areAllCompleted: lesson[$i] "${lessons[i].title}" status=${lessons[i].status}');
      if (lessons[i].status != LessonStatus.completed) return false;
    }
    return true;
  }

  Widget _buildSectionHeader(String title, String subtitle, int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SECTION ${index + 1}, UNIT ${index + 1}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle.isNotEmpty ? subtitle : title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  double _getNodeOffset(int indexInLevel) {
    const amplitude = 80.0;
    return sin(indexInLevel * pi / 2) * amplitude;
  }

  Widget _buildLessonRow(
      BuildContext context, Lesson lesson, int indexInLevel, int globalIndex) {
    final offset = _getNodeOffset(indexInLevel);
    final nodeType = getNodeTypeForIndex(globalIndex);
    final isSelected = _selectedLessonId == lesson.id;

    final showOwl =
        lesson.status == LessonStatus.locked && nodeType == 'chest';

    // Calculate the center position of the node
    // offset > 0 means node is to the right, so owl goes to the left
    // offset < 0 means node is to the left, so owl goes to the right
    final screenWidth = MediaQuery.of(context).size.width;
    final nodeCenter = screenWidth / 2 + offset;
    // Place owl with a gap from the node edge (node is ~96px wide)
    final owlOnLeft = offset >= 0;
    final owlLeft = owlOnLeft
        ? (nodeCenter - 96 / 2 - 72 - 8).clamp(4.0, screenWidth - 76)
        : (nodeCenter + 96 / 2 + 8).clamp(4.0, screenWidth - 76);

    return Column(
      children: [
        SizedBox(
          height: 110,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Align(
                alignment: Alignment.center,
                child: Transform.translate(
                  offset: Offset(offset, 0),
                  child: LessonNode(
                    lesson: lesson,
                    isSelected: isSelected,
                    index: globalIndex,
                    displayNodeType: nodeType,
                    onTap: () {
                      debugPrint('>>> TAP: ${lesson.id} "${lesson.title}" status=${lesson.status}');
                      if (lesson.status == LessonStatus.locked) {
                        debugPrint('>>> TAP: BLOCKED - lesson is locked!');
                        return;
                      }
                      setState(() {
                        _selectedLessonId = isSelected ? null : lesson.id;
                      });
                    },
                  ),
                ),
              ),
              if (showOwl)
                Positioned(
                  top: 16,
                  left: owlLeft,
                  child: const _AnimatedOwlMascot(),
                ),
            ],
          ),
        ),
        // Popup below selected node — tap START to open quiz
        if (isSelected && lesson.status != LessonStatus.locked)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: LessonPopup(
              lesson: lesson,
              xpReward: lesson.exercises.length * 10,
              onStart: () => _startLesson(context, lesson.id),
            ),
          ),
      ],
    );
  }

  Widget _buildRewardChestRow(
      BuildContext context, int afterIndex, bool lessonsCompleted,
      Set<String> claimedRewardIds) {
    final offset = _getNodeOffset(afterIndex + 1);
    final chestNumber = (afterIndex ~/ 2) + 1;
    final rewardId = 'reward_$chestNumber';
    final isClaimed = claimedRewardIds.contains(rewardId);

    // Sequential unlock: lessons must be completed AND previous chest must be claimed (or this is the first chest)
    final previousRewardId = 'reward_${chestNumber - 1}';
    final isPreviousClaimed =
        chestNumber <= 1 || claimedRewardIds.contains(previousRewardId);
    final isUnlocked = lessonsCompleted && isPreviousClaimed && !isClaimed;

    debugPrint('>>> CHEST #$chestNumber ($rewardId): isClaimed=$isClaimed, lessonsCompleted=$lessonsCompleted, isPreviousClaimed=$isPreviousClaimed, isUnlocked=$isUnlocked, claimedIds=$claimedRewardIds');

    return SizedBox(
      height: 100,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Transform.translate(
            offset: Offset(offset * 0.5, 0),
            child: GestureDetector(
              onTap: isUnlocked
                  ? () => _showRewardDialog(context, afterIndex)
                  : null,
              child: _buildChestWidget(
                isUnlocked: isUnlocked,
                isClaimed: isClaimed,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChestWidget({
    required bool isUnlocked,
    required bool isClaimed,
  }) {
    // Determine colors based on state
    final List<Color> gradientColors;
    final Color stripColor;
    final Color baseColor;
    final IconData icon;
    final Color iconColor;
    final List<BoxShadow>? shadows;

    if (isClaimed) {
      // Already claimed - green checkmark look
      gradientColors = const [Color(0xFF2D6A1E), Color(0xFF1E4A14)];
      stripColor = const Color(0xFF1E4A14);
      baseColor = const Color(0xFF1A3D10);
      icon = Icons.check_circle_rounded;
      iconColor = AppTheme.correctGreen;
      shadows = [
        BoxShadow(
          color: AppTheme.correctGreen.withValues(alpha: 0.25),
          blurRadius: 8,
          spreadRadius: 1,
        ),
      ];
    } else if (isUnlocked) {
      // Unlocked - gold glow
      gradientColors = const [Color(0xFFFFD700), Color(0xFFFF8C00)];
      stripColor = const Color(0xFFB8860B);
      baseColor = const Color(0xFFB8860B);
      icon = Icons.auto_awesome;
      iconColor = Colors.white;
      shadows = [
        BoxShadow(
          color: AppTheme.goldYellow.withValues(alpha: 0.4),
          blurRadius: 12,
          spreadRadius: 2,
        ),
      ];
    } else {
      // Locked
      gradientColors = const [Color(0xFF4A5568), Color(0xFF2D3748)];
      stripColor = const Color(0xFF374151);
      baseColor = const Color(0xFF1F2937);
      icon = Icons.lock_rounded;
      iconColor = const Color(0xFF6B7280);
      shadows = null;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 72,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: gradientColors,
            ),
            boxShadow: shadows,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 18,
                left: 4,
                right: 4,
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: stripColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Icon(icon, color: iconColor, size: 24),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 64,
          height: 6,
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ],
    );
  }

  void _showRewardDialog(BuildContext context, int afterIndex) async {
    final chestNumber = (afterIndex ~/ 2) + 1;
    final rewardId = 'reward_$chestNumber';

    // Check if already claimed before opening
    final progress = sl<ProgressLocalDatasource>();
    final data = progress.getProgress();
    final alreadyClaimed = (data['claimedRewardIds'] as List<String>).contains(rewardId);
    if (alreadyClaimed) {
      debugPrint('>>> LEARNING PATH: $rewardId already claimed, not opening');
      return;
    }

    final xpBonus = chestNumber * 25;
    final bloc = context.read<LearningPathBloc>();

    await Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (context, animation, secondaryAnimation) =>
            RiveRewardScreen(
          chestNumber: chestNumber,
          xpBonus: xpBonus,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );

    // Refresh the learning path to update chest states after claiming
    debugPrint('>>> LEARNING PATH: Returned from reward screen, refreshing...');
    if (mounted) {
      bloc.add(LearningPathRefreshRequested());
    }
  }

  // Owl mascot is now a separate animated widget below

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.darkBg,
        border: Border(
          top: BorderSide(color: AppTheme.darkSurface, width: 1),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              icon: Icons.home_rounded,
              color: AppTheme.primaryGreen,
              isSelected: true,
            ),
            _NavItem(
              icon: Icons.inventory_2_rounded,
              color: AppTheme.goldYellow,
            ),
            _NavItem(
              icon: Icons.emoji_events_rounded,
              color: Colors.brown.shade300,
            ),
            _NavItem(
              icon: Icons.favorite_rounded,
              color: AppTheme.heartPink,
            ),
            _NavItem(
              icon: Icons.auto_awesome,
              color: AppTheme.gemBlue,
            ),
            GestureDetector(
              onTap: () => _showProfileMenu(context),
              child: _NavItem(
                icon: Icons.more_horiz,
                color: AppTheme.lightningPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileMenu(BuildContext context) {
    final auth = sl<AuthLocalDatasource>();
    final email = auth.savedEmail ?? 'User';

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textGrey.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            // User info
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.2),
                  child: const Icon(
                    Icons.person_rounded,
                    color: AppTheme.primaryGreen,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        style: const TextStyle(
                          color: AppTheme.textGrey,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Divider(color: AppTheme.darkSurface, height: 1),
            const SizedBox(height: 12),
            // Logout button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  _showLogoutConfirmation(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.incorrectRed.withValues(alpha: 0.15),
                  foregroundColor: AppTheme.incorrectRed,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout_rounded, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'LOGOUT',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.incorrectRed.withValues(alpha: 0.15),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: AppTheme.incorrectRed,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Logout?',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your progress is saved locally.\nYou can sign in again anytime.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textGrey,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              // Logout confirm
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.of(dialogContext).pop();
                    await _performLogout(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.incorrectRed,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'YES, LOGOUT',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Cancel
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text(
                    'CANCEL',
                    style: TextStyle(
                      color: AppTheme.textGrey,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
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

  Future<void> _performLogout(BuildContext context) async {
    final navigator = Navigator.of(context);
    final auth = sl<AuthLocalDatasource>();
    await auth.logout();
    if (mounted) {
      navigator.pushNamedAndRemoveUntil('/auth', (_) => false);
    }
  }

  void _startLesson(BuildContext context, String lessonId) async {
    debugPrint('>>> START LESSON: $lessonId');
    final bloc = context.read<LearningPathBloc>();
    await Navigator.of(context).pushNamed('/lesson', arguments: lessonId);
    debugPrint('>>> RETURNED from lesson: $lessonId, refreshing...');
    if (mounted) {
      setState(() => _selectedLessonId = null);
      bloc.add(LearningPathRefreshRequested());
    }
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final bool isSelected;

  const _NavItem({
    required this.icon,
    required this.color,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: isSelected
          ? BoxDecoration(
              color: AppTheme.darkSurface,
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: color.withValues(alpha: 0.3), width: 2),
            )
          : null,
      child: Icon(
        icon,
        color: isSelected ? color : AppTheme.textGrey,
        size: 26,
      ),
    );
  }
}

/// Animated owl mascot that bobs and blinks beside locked lesson nodes
class _AnimatedOwlMascot extends StatefulWidget {
  const _AnimatedOwlMascot();

  @override
  State<_AnimatedOwlMascot> createState() => _AnimatedOwlMascotState();
}

class _AnimatedOwlMascotState extends State<_AnimatedOwlMascot>
    with TickerProviderStateMixin {
  late AnimationController _bobController;
  late Animation<double> _bobAnimation;
  late AnimationController _blinkController;
  late Animation<double> _blinkAnimation;

  @override
  void initState() {
    super.initState();

    // Gentle bobbing up and down
    _bobController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    _bobAnimation = Tween<double>(begin: 0, end: -6).animate(
      CurvedAnimation(parent: _bobController, curve: Curves.easeInOut),
    );

    // Periodic blinking
    _blinkController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _blinkAnimation = Tween<double>(begin: 1.0, end: 0.1).animate(
      CurvedAnimation(parent: _blinkController, curve: Curves.easeInOut),
    );
    _startBlinking();
  }

  void _startBlinking() async {
    while (mounted) {
      await Future.delayed(Duration(milliseconds: 2500 + (DateTime.now().millisecond % 1500)));
      if (!mounted) return;
      await _blinkController.forward();
      if (!mounted) return;
      await _blinkController.reverse();
    }
  }

  @override
  void dispose() {
    _bobController.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  // Duolingo green owl colors
  static const Color _owlBody = Color(0xFF58CC02);
  static const Color _owlBodyDark = Color(0xFF4BAC00);
  static const Color _owlBelly = Color(0xFFA8E86C);
  static const Color _owlEyeWhite = Color(0xFFFFFFFF);
  static const Color _owlBeak = Color(0xFFFF9600);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_bobController, _blinkController]),
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _bobAnimation.value),
          child: SizedBox(
            width: 72,
            height: 78,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Body
                Positioned(
                  top: 6,
                  child: Container(
                    width: 60,
                    height: 62,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [_owlBody, _owlBodyDark],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _owlBody.withValues(alpha: 0.3),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
                // Belly patch
                Positioned(
                  top: 36,
                  child: Container(
                    width: 32,
                    height: 26,
                    decoration: BoxDecoration(
                      color: _owlBelly,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                // Left ear
                Positioned(
                  top: 0,
                  left: 10,
                  child: Transform.rotate(
                    angle: -0.3,
                    child: Container(
                      width: 14,
                      height: 20,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [_owlBodyDark, _owlBody],
                        ),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),
                // Right ear
                Positioned(
                  top: 0,
                  right: 10,
                  child: Transform.rotate(
                    angle: 0.3,
                    child: Container(
                      width: 14,
                      height: 20,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [_owlBodyDark, _owlBody],
                        ),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),
                // Eyes and beak
                Positioned(
                  top: 18,
                  child: Column(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildEye(_blinkAnimation.value),
                          const SizedBox(width: 6),
                          _buildEye(_blinkAnimation.value),
                        ],
                      ),
                      const SizedBox(height: 2),
                      // Beak (orange triangle)
                      CustomPaint(
                        size: const Size(14, 10),
                        painter: _BeakPainter(),
                      ),
                    ],
                  ),
                ),
                // Left wing
                Positioned(
                  top: 34,
                  left: 2,
                  child: Transform.rotate(
                    angle: 0.2,
                    child: Container(
                      width: 12,
                      height: 20,
                      decoration: BoxDecoration(
                        color: _owlBodyDark,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
                // Right wing
                Positioned(
                  top: 34,
                  right: 2,
                  child: Transform.rotate(
                    angle: -0.2,
                    child: Container(
                      width: 12,
                      height: 20,
                      decoration: BoxDecoration(
                        color: _owlBodyDark,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
                // Feet
                Positioned(
                  bottom: 0,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 14,
                        height: 6,
                        decoration: BoxDecoration(
                          color: _owlBeak,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 14,
                        height: 6,
                        decoration: BoxDecoration(
                          color: _owlBeak,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEye(double openAmount) {
    final clampedOpen = openAmount.clamp(0.15, 1.0);
    return Container(
      width: 18,
      height: 18 * clampedOpen,
      decoration: BoxDecoration(
        color: _owlEyeWhite,
        shape: clampedOpen > 0.5 ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: clampedOpen <= 0.5 ? BorderRadius.circular(9) : null,
        border: Border.all(color: _owlBodyDark, width: 2),
      ),
      child: clampedOpen > 0.5
          ? Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF1A1A2E),
                ),
                child: Align(
                  alignment: const Alignment(0.3, -0.3),
                  child: Container(
                    width: 3,
                    height: 3,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _BeakPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFF9600)
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
