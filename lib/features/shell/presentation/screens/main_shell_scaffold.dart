import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../ai/presentation/screens/ai_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../master/presentation/cubit/master_cubit.dart';
import '../../../navigation/presentation/widgets/premium_bottom_nav.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../search/presentation/screens/search_screen.dart';
import '../widgets/create_bottom_sheet.dart';

class MainShellScaffold extends StatefulWidget {
  final int index;
  const MainShellScaffold({super.key, this.index = 0});

  @override
  State<MainShellScaffold> createState() => _MainShellScaffoldState();
}

class _MainShellScaffoldState extends State<MainShellScaffold> {
  late int _currentIndex;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.index;
    context.read<MasterCubit>().loadMasters();
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _navigateToSearch() {
    setState(() => _currentIndex = 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onSearchTap: _navigateToSearch),
      SearchScreen(focusNode: _searchFocusNode),
      const AiScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        heroTag: 'main_shell_fab',
        onPressed: _showCreateBottomSheet,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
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
