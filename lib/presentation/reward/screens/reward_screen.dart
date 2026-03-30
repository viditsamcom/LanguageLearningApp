import 'package:flutter/material.dart';
import 'package:rive/rive.dart' as rive;
import '../../../core/theme/app_theme.dart';

class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key});

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> {
  late final rive.FileLoader _fileLoader;

  @override
  void initState() {
    super.initState();
    _fileLoader = rive.FileLoader.fromAsset(
      'assets/rive/new_design.riv',
      riveFactory: rive.Factory.flutter,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: Stack(
        children: [
          Positioned.fill(
            child: rive.RiveWidgetBuilder(
              fileLoader: _fileLoader,
              stateMachineSelector:
                  const rive.StateMachineNamed('State Machine 2'),
              onLoaded: (_) {},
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
                            color: AppTheme.goldYellow
                                .withValues(alpha: 0.5)),
                        const SizedBox(height: 16),
                        Text('Error: ${state.error}',
                            style: const TextStyle(
                                color: AppTheme.incorrectRed,
                                fontSize: 12),
                            textAlign: TextAlign.center),
                      ],
                    ),
                  );
                }
                return const Center(
                  child: CircularProgressIndicator(
                      color: AppTheme.goldYellow),
                );
              },
            ),
          ),
          // Cover the Rive's built-in back arrow (top-left)
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              width: 80,
              height: 80,
              color: AppTheme.darkBg,
            ),
          ),
          // Cover the Rive's "0/2 Claimed" text (top-right)
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              width: 120,
              height: 80,
              color: AppTheme.darkBg,
            ),
          ),
        ],
      ),
    );
  }
}
