import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class TreasureRewardItem extends StatefulWidget {
  final String rewardName;
  final int xp;
  final String iconType;
  final bool isClaimed;
  final bool isUnlocked;
  final bool justClaimed;
  final VoidCallback? onClaim;

  const TreasureRewardItem({
    super.key,
    required this.rewardName,
    required this.xp,
    this.iconType = 'coins',
    required this.isClaimed,
    required this.isUnlocked,
    this.justClaimed = false,
    this.onClaim,
  });

  @override
  State<TreasureRewardItem> createState() => _TreasureRewardItemState();
}

class _TreasureRewardItemState extends State<TreasureRewardItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _shineAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.15), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 0.95), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _shineAnim = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.justClaimed) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(TreasureRewardItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.justClaimed && !oldWidget.justClaimed) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.justClaimed ? _scaleAnim.value : 1.0,
          child: _buildCard(),
        );
      },
    );
  }

  Widget _buildCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.isClaimed
              ? [
                  const Color(0xFF5A3A1A),
                  const Color(0xFF7A5A2A),
                ]
              : widget.isUnlocked
                  ? [
                      const Color(0xFF4A3A2A),
                      const Color(0xFF6A5A3A),
                    ]
                  : [
                      const Color(0xFF3A2A1A),
                      const Color(0xFF4A3A2A),
                    ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.isClaimed
              ? AppTheme.treasureGold.withValues(alpha: 0.6)
              : widget.isUnlocked
                  ? AppTheme.treasureGold.withValues(alpha: 0.3)
                  : Colors.brown.shade800,
          width: 2,
        ),
        boxShadow: widget.justClaimed
            ? [
                BoxShadow(
                  color: AppTheme.treasureGold.withValues(alpha: 0.4),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            // Shine effect
            if (widget.justClaimed)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return ShaderMask(
                      shaderCallback: (bounds) {
                        return LinearGradient(
                          begin: Alignment(_shineAnim.value - 1, 0),
                          end: Alignment(_shineAnim.value, 0),
                          colors: [
                            Colors.transparent,
                            Colors.white.withValues(alpha: 0.15),
                            Colors.transparent,
                          ],
                        ).createShader(bounds);
                      },
                      blendMode: BlendMode.srcATop,
                      child: Container(color: Colors.white),
                    );
                  },
                ),
              ),
            // Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // Icon
                  _buildRewardIcon(),
                  const SizedBox(width: 16),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.rewardName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.bolt, color: AppTheme.goldYellow, size: 16),
                            Text(
                              ' ${widget.xp}',
                              style: TextStyle(
                                color: AppTheme.goldYellow,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Action button
                  _buildActionButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRewardIcon() {
    IconData icon;
    Color color;
    switch (widget.iconType) {
      case 'coins':
        icon = Icons.monetization_on_rounded;
        color = AppTheme.goldYellow;
      case 'chest':
        icon = Icons.inventory_2_rounded;
        color = const Color(0xFFCD853F);
      case 'gems':
        icon = Icons.diamond_rounded;
        color = AppTheme.gemBlue;
      default:
        icon = Icons.card_giftcard;
        color = AppTheme.goldYellow;
    }

    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 30),
    );
  }

  Widget _buildActionButton() {
    if (widget.isClaimed) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.correctGreen.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.check, color: AppTheme.correctGreen, size: 24),
      );
    }

    if (widget.isUnlocked) {
      return GestureDetector(
        onTap: widget.onClaim,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryGreen.withValues(alpha: 0.4),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Text(
            'FREE',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.lock, color: Colors.grey, size: 20),
    );
  }
}
