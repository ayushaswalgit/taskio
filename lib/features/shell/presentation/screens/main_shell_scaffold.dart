import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../dashboard/presentation/screens/dashboard_screen.dart';
import '../../../goal/presentation/screens/goal_list_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../master/presentation/cubit/master_cubit.dart';
import '../../../navigation/presentation/widgets/premium_bottom_nav.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../reminder/presentation/screens/reminder_screen.dart';
import '../../../statistics/presentation/screens/statistics_screen.dart';
import '../../../tasks_home/presentation/screens/task_home_screen.dart';
import '../../../upload/presentation/screens/upload_screen.dart';
import '../widgets/create_bottom_sheet.dart';


class MainShellScaffold extends StatefulWidget {

  final int index ;
  const MainShellScaffold({super.key, this .index=0});

  @override
  State<MainShellScaffold> createState() => _MainShellScaffoldState();
}

class _MainShellScaffoldState extends State<MainShellScaffold> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.index;
    context.read<MasterCubit>().loadMasters();
  }

  static const _pages = <Widget>[
    HomeScreen(),
    ReminderScreen(),
  /*  DashboardScreen(),*/
    StatisticsScreen(),
    UploadScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(floatingActionButton: FloatingActionButton(
      onPressed:_showCreateBottomSheet,
      child: const Icon(Icons.add),
    ),floatingActionButtonLocation:
    FloatingActionButtonLocation.centerDocked,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: PremiumBottomNav(
        currentIndex: _currentIndex,
        onTabSelected: (index) {
          if (index == _currentIndex) return;
          setState(() => _currentIndex = index);
        },
      ),
    );
  }
  void _showCreateBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const CreateBottomSheet(),
    );
  }
}
