import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/lesson.dart';

/// Node type icons that cycle through the path
const List<String> nodeTypeCycle = [
  'star',
  'star',
  'chest',
  'headphones',
  'dumbbell',
  'camera',
];

/// Get the node type for a given lesson index
String getNodeTypeForIndex(int index) {
  return nodeTypeCycle[index % nodeTypeCycle.length];
}

class LessonNode extends StatefulWidget {
  final Lesson lesson;
  final bool isSelected;
  final VoidCallback? onTap;
  final int index;
  final String displayNodeType;

  const LessonNode({
    super.key,
    required this.lesson,
    this.isSelected = false,
    this.onTap,
    this.index = 0,
    this.displayNodeType = 'star',
  });

  @override
  State<LessonNode> createState() => _LessonNodeState();
}

class _LessonNodeState extends State<LessonNode>
    with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;
  late AnimationController _entranceController;
  late Animation<double> _entranceScale;
  late Animation<double> _entranceOpacity;
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _bounceAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -12), weight: 25),
      TweenSequenceItem(tween: Tween(begin: -12, end: 0), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 0, end: -6), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -6, end: 0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 0, end: 0), weight: 15),
    ]).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.easeInOut,
    ));

    _entranceController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _entranceScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.elasticOut,
      ),
    );
    _entranceOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _glowAnimation = Tween<double>(begin: 0.2, end: 0.6).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    Future.delayed(Duration(milliseconds: 80 * widget.index), () {
      if (mounted) _entranceController.forward();
    });

    if (widget.lesson.status == LessonStatus.unlocked) {
      _bounceController.repeat();
      _glowController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(LessonNode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.lesson.status == LessonStatus.unlocked) {
      if (!_bounceController.isAnimating) _bounceController.repeat();
      if (!_glowController.isAnimating) _glowController.repeat(reverse: true);
    } else {
      _bounceController.stop();
      _bounceController.reset();
      _glowController.stop();
      _glowController.reset();
    }
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _entranceController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  static const double _nodeSize = 88.0;
  static const double _innerSize = 72.0;

  @override
  Widget build(BuildContext context) {
    final isUnlocked = widget.lesson.status == LessonStatus.unlocked;
    final isCompleted = widget.lesson.status == LessonStatus.completed;
    final isLocked = widget.lesson.status == LessonStatus.locked;

    return DuoAnimatedBuilder(
      listenable: Listenable.merge([
        _entranceController,
        _bounceController,
        _glowController,
      ]),
      builder: (context) {
        return Opacity(
          opacity: _entranceOpacity.value,
          child: Transform.scale(
            scale: _entranceScale.value,
            child: Transform.translate(
              offset: Offset(0, isUnlocked ? _bounceAnimation.value : 0),
              child: GestureDetector(
                onTap: !isLocked ? widget.onTap : null,
                child: SizedBox(
                  width: _nodeSize + 8,
                  height: _nodeSize + 12,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      // Outer glow for unlocked
                      if (isUnlocked)
                        Positioned(
                          top: 0,
                          child: Container(
                            width: _nodeSize,
                            height: _nodeSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryGreen
                                      .withValues(alpha: _glowAnimation.value),
                                  blurRadius: 20,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                          ),
                        ),
                      // Outer ring for unlocked
                      if (isUnlocked)
                        Positioned(
                          top: 0,
                          child: Container(
                            width: _nodeSize,
                            height: _nodeSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.darkGreen,
                                width: 5,
                              ),
                            ),
                          ),
                        ),
                      // 3D bottom shadow
                      if (isCompleted || isUnlocked)
                        Positioned(
                          top: 8,
                          child: Container(
                            width: isUnlocked ? _innerSize : _innerSize + 4,
                            height: isUnlocked ? _innerSize : _innerSize + 4,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF3E8E00),
                            ),
                          ),
                        ),
                      if (isLocked)
                        Positioned(
                          top: 8,
                          child: Container(
                            width: _innerSize + 4,
                            height: _innerSize + 4,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF2A3740),
                            ),
                          ),
                        ),
                      // Main circle
                      Positioned(
                        top: isUnlocked ? ((_nodeSize - _innerSize) / 2) : 2,
                        child: Container(
                          width: isUnlocked ? _innerSize : _innerSize + 4,
                          height: isUnlocked ? _innerSize : _innerSize + 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _nodeColor,
                          ),
                          child: Center(
                            child: _buildIcon(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildIcon() {
    final isLocked = widget.lesson.status == LessonStatus.locked;
    final iconData = _getNodeTypeIcon();
    final size = isLocked ? 30.0 : 32.0;

    return Icon(
      iconData,
      color: _iconColor,
      size: size,
    );
  }

  Color get _nodeColor {
    return switch (widget.lesson.status) {
      LessonStatus.completed => AppTheme.primaryGreen,
      LessonStatus.unlocked => AppTheme.primaryGreen,
      LessonStatus.locked => AppTheme.lockedNodeGrey,
    };
  }

  Color get _iconColor {
    return switch (widget.lesson.status) {
      LessonStatus.completed => Colors.white,
      LessonStatus.unlocked => Colors.white,
      LessonStatus.locked => AppTheme.textDarkGrey,
    };
  }

  IconData _getNodeTypeIcon() {
    // Completed and unlocked always show the assigned node type icon
    return switch (widget.displayNodeType) {
      'star' => Icons.star_rounded,
      'chest' => Icons.inventory_2_rounded,
      'headphones' => Icons.headphones_rounded,
      'dumbbell' => Icons.fitness_center_rounded,
      'camera' => Icons.videocam_rounded,
      _ => Icons.star_rounded,
    };
  }
}

class DuoAnimatedBuilder extends StatelessWidget {
  final Listenable listenable;
  final Widget Function(BuildContext context) builder;

  const DuoAnimatedBuilder({
    super.key,
    required this.listenable,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return _DuoAnimatedBuilderWidget(
      listenable: listenable,
      builder: builder,
    );
  }
}

class _DuoAnimatedBuilderWidget extends AnimatedWidget {
  final Widget Function(BuildContext context) builder;

  const _DuoAnimatedBuilderWidget({
    required super.listenable,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) => builder(context);
}
