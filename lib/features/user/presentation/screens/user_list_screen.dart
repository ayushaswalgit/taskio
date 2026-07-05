import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../cubit/user_cubit.dart';
import '../cubit/user_state.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<UserCubit>().fetchUsers();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserCubit, UserState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == UserStatus.error) {
          return Center(
            child: Text(
              state.errorMessage.replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center,
            ),
          );
        }
        if (state.users.isEmpty) {
          return const Center(child: Text('No users found'));
        }

        return RefreshIndicator(
          onRefresh: () => context.read<UserCubit>().fetchUsers(),
          child: Column(
            children: [
              //Text('Welcome ${}'),
              ListView.separated(
                padding: EdgeInsets.all(16.w),
                itemCount: state.users.length,
                separatorBuilder: (_, __) => SizedBox(height: 10.h),
                itemBuilder: (context, index) {
                  final user = state.users[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text(user.name.isEmpty ? '?' : user.name[0])),
                      title: Text(user.name, style: TextStyle(fontSize: 15.sp)),
                      subtitle: Text(user.email),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
