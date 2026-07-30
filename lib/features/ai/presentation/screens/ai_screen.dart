import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import '../widgets/ai_coming_soon_view.dart';

class AiScreen extends StatelessWidget {
  const AiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: AiComingSoonView(),
      ),
    );
  }
}
