import 'package:flutter/material.dart';
import 'package:rive/rive.dart' as rive;
import '../../../core/theme/app_theme.dart';
import '../../../data/datasources/local/progress_local_datasource.dart';
import '../../../injection.dart';

/// Rive input mapping:
///   chestNumber=1 → Number input: "Number 1", trigger: "claim"
///   chestNumber=2 → Number input: "Number 2", trigger: "claim 1"
///   chestNumber=3 → Number input: "Number 3", trigger: "claim 2"
///
/// Number values: 0 = locked, 1 = unlocked/claimed
class RiveRewardScreen extends StatefulWidget {
  final int chestNumber; // 1, 2, or 3
  final int xpBonus;

  const RiveRewardScreen({
    super.key,
    required this.chestNumber,
    required this.xpBonus,
  });

  @override
  State<RiveRewardScreen> createState() => _RiveRewardScreenState();
}

class _RiveRewardScreenState extends State<RiveRewardScreen> {
  late final rive.FileLoader _fileLoader;
  rive.StateMachine? _stateMachine;
  late final Future<void> _claimFuture;

  @override
  void initState() {
    super.initState();
    _fileLoader = rive.FileLoader.fromAsset(
      'assets/rive/new_design.riv',
      riveFactory: rive.Factory.flutter,
    );
    // Claim immediately and store the future so PopScope can await it
    _claimFuture = _claimReward();
  }

  /// Save the claim to Hive immediately
  Future<void> _claimReward() async {
    final rewardId = 'reward_${widget.chestNumber}';
    final progress = sl<ProgressLocalDatasource>();
    await progress.claimReward(rewardId, widget.xpBonus);
    debugPrint('>>> CLAIMED: $rewardId (xp=${widget.xpBonus})');
    // Verify
    final data = progress.getProgress();
    debugPrint('>>> CLAIMED IDS NOW: ${data['claimedRewardIds']}');
  }

  void _onRiveLoaded(rive.RiveLoaded state) {
    _stateMachine = state.controller.stateMachine;

    final progress = sl<ProgressLocalDatasource>();
    final data = progress.getProgress();
    final claimedIds = data['claimedRewardIds'] as List<String>;

    // Set all Number inputs based on claimed state
    // Number 1 → reward_1, Number 2 → reward_2, Number 3 → reward_3
    for (int i = 1; i <= 3; i++) {
      final isClaimed = claimedIds.contains('reward_$i');
      final input = _stateMachine!.number('Number $i');
      if (input != null) {
        input.value = isClaimed ? 1.0 : 0.0;
        debugPrint('>>> RIVE INPUT: "Number $i" = ${input.value}');
      }
    }

    // Fire the claim trigger for the current chest
    // chestNumber=1 → "claim", chestNumber=2 → "claim 1", chestNumber=3 → "claim 2"
    final triggerName = widget.chestNumber == 1
        ? 'claim'
        : 'claim ${widget.chestNumber - 1}';
    final trigger = _stateMachine!.trigger(triggerName);
    if (trigger != null) {
      trigger.fire();
      debugPrint('>>> RIVE TRIGGER: "$triggerName" fired');
    }
  }

  @override
  void dispose() {
    _stateMachine?.removeEventListener((_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        // Wait for Hive write to finish before allowing back
        final navigator = Navigator.of(context);
        await _claimFuture;
        if (mounted) navigator.pop();
      },
      child: Scaffold(
        backgroundColor: AppTheme.darkBg,
        body: Stack(
          children: [
            // Full screen Rive animation
            Positioned.fill(
              child: rive.RiveWidgetBuilder(
                fileLoader: _fileLoader,
                stateMachineSelector:
                    const rive.StateMachineNamed('State Machine 2'),
                onLoaded: _onRiveLoaded,
                builder: (context, state) {
                  if (state is rive.RiveLoaded) {
                    return rive.RiveWidget(
                      controller: state.controller,
                      fit: rive.Fit.contain,
                      hitTestBehavior: rive.RiveHitTestBehavior.opaque,
                    );
                  }
                  if (state is rive.RiveFailed) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.card_giftcard,
                              size: 80,
                              color:
                                  AppTheme.goldYellow.withValues(alpha: 0.5)),
                          const SizedBox(height: 16),
                          Text('Error: ${state.error}',
                              style: const TextStyle(
                                  color: AppTheme.incorrectRed, fontSize: 12),
                              textAlign: TextAlign.center),
                        ],
                      ),
                    );
                  }
                  return const Center(
                    child:
                        CircularProgressIndicator(color: AppTheme.goldYellow),
                  );
                },
              ),
            ),
            // Cover Rive's built-in back arrow (top-left)
            Positioned(
              top: 0,
              left: 0,
              child: Container(width: 80, height: 80, color: AppTheme.darkBg),
            ),
            // Cover Rive's "0/2 Claimed" text (top-right)
            Positioned(
              top: 0,
              right: 0,
              child:
                  Container(width: 120, height: 80, color: AppTheme.darkBg),
            ),
          ],
        ),
      ),
    );
  }
}
