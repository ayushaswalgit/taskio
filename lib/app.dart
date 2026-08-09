import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frameflow/features/task/domain/usecases/get_task_by_goal.dart';
import 'package:hive/hive.dart';
import 'app/app_view.dart';
import 'core/network/dio_client.dart';
import 'core/network/network_info_service.dart';
import 'core/storage/secure_storage_service.dart';
import 'features/auth/data/datasource/auth_local_data_source.dart';
import 'features/auth/data/datasource/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/check_auth_status_use_case.dart';
import 'features/auth/domain/usecases/login_use_case.dart';
import 'features/auth/domain/usecases/logout_use_case.dart';
import 'features/auth/domain/usecases/register_use_case.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/goal/data/datasource/goal_local_data_source.dart';
import 'features/goal/data/datasource/goal_remote_data_source.dart';
import 'features/goal/data/repositories/goal_local_repository_impl.dart';
import 'features/goal/domain/repositories/goal_repository.dart';
import 'features/sync/presentation/cubit/sync_cubit.dart';
import 'features/sync/services/sync_service.dart';
import 'features/goal/domain/usecases/create_goal_use_case.dart';
import 'features/goal/domain/usecases/delete_goal_use_case.dart';
import 'features/goal/domain/usecases/get_goal_by_id_use_case.dart';
import 'features/goal/domain/usecases/get_goals_use_case.dart';
import 'features/goal/domain/usecases/toggle_goal_completion_use_case.dart';
import 'features/goal/domain/usecases/update_goal_use_case.dart';
import 'features/goal/presentation/cubit/goal_cubit.dart';
import 'features/search/presentation/cubit/search_cubit.dart';
import 'features/home/domain/usecases/load_home_dashboard_use_case.dart';
import 'features/home/presentation/cubit/home_cubit.dart';
import 'features/master/data/datasource/master_remote_data_source.dart';
import 'features/master/data/repositories/master_repository_impl.dart';
import 'features/master/domain/repositories/master_repository.dart';
import 'features/master/domain/usecases/get_priorities_use_case.dart';
import 'features/master/domain/usecases/get_task_statuses_use_case.dart';
import 'features/master/presentation/cubit/master_cubit.dart';
import 'features/reminder/data/datasource/reminder_local_datasource.dart';
import 'features/reminder/data/models/reminder_model.dart';
import 'features/reminder/data/repositories/reminder_repository_impl.dart';
import 'features/reminder/domain/repositories/reminder_repository.dart';
import 'features/reminder/domain/usecases/add_reminder_use_case.dart';
import 'features/reminder/domain/usecases/delete_reminder_use_case.dart' show DeleteReminderUseCase;
import 'features/reminder/domain/usecases/get_reminders_use_case.dart';
import 'features/reminder/domain/usecases/update_reminder_use_case.dart';
import 'features/reminder/presentation/cubit/reminder_cubit.dart';
import 'features/task/data/datasource/subtask_local_data_source.dart';
import 'features/task/data/datasource/subtask_remote_data_source.dart';
import 'features/task/data/datasource/task_local_data_source.dart';
import 'features/task/data/datasource/task_remote_data_source.dart';
import 'features/task/data/repositories/subtask_repository_impl.dart';
import 'features/task/data/repositories/task_local_repository_impl.dart';
import 'features/task/domain/repositories/subtask_repository.dart';
import 'features/task/domain/repositories/task_repository.dart';
import 'features/task/domain/usecases/add_subtask_use_case.dart';
import 'features/task/domain/usecases/create_task_use_case.dart';
import 'features/task/domain/usecases/delete_subtask_use_case.dart';
import 'features/task/domain/usecases/delete_task_use_case.dart';
import 'features/task/domain/usecases/get_subtasks_for_task_use_case.dart';
import 'features/task/domain/usecases/get_task_by_id_use_case.dart';
import 'features/task/domain/usecases/get_tasks_use_case.dart';
import 'features/task/domain/usecases/toggle_subtask_completion_use_case.dart';
import 'features/task/domain/usecases/toggle_task_completion_use_case.dart';
import 'features/task/domain/usecases/update_task_use_case.dart';
import 'features/task/presentation/cubit/subtask_cubit.dart';
import 'features/task/presentation/cubit/task_cubit.dart';
import 'features/upload/data/datasource/upload_remote_data_source.dart';
import 'features/user/data/datasource/user_local_data_source.dart';
import 'features/user/data/repositories/cached_user_repository_impl.dart';
import 'features/user/data/repositories/user_repository_impl.dart';
import 'features/user/data/datasource/user_remote_data_source.dart';
import 'features/user/domain/repositories/cached_user_repository.dart';
import 'features/user/domain/repositories/user_repository.dart';
import 'features/user/domain/usecases/get_cached_user_use_case.dart';
import 'features/user/domain/usecases/get_users_use_case.dart';
import 'features/tasks_home/domain/usecases/filter_tasks_for_category_use_case.dart';
import 'features/tasks_home/domain/usecases/load_tasks_home_use_case.dart';
import 'features/user/presentation/cubit/user_cubit.dart';
import 'features/upload/data/repositories/upload_repository_impl.dart';
import 'features/upload/domain/repositories/upload_repository.dart';
import 'features/upload/domain/usecases/generate_caption_use_case.dart';
import 'features/upload/domain/usecases/upload_images_use_case.dart';
import 'features/upload/presentation/cubit/upload_cubit.dart';
import 'features/video/data/datasource/video_remote_data_source.dart';
import 'features/video/data/repositories/video_repository_impl.dart';
import 'features/video/domain/repositories/video_repository.dart';
import 'features/video/domain/usecases/generate_video_use_case.dart';
import 'features/video/presentation/cubit/video_cubit.dart';
import 'features/profile/presentation/cubit/profile_cubit.dart';
import 'features/tasks_home/presentation/cubit/tasks_home_cubit.dart';

class FrameFlowApp extends StatelessWidget {
  const FrameFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = SecureStorageService();
    final dioClient = DioClient(storage: storage);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<SecureStorageService>.value(value: storage),
        RepositoryProvider<NetworkInfoService>(
          create: (_) => NetworkInfoService(),
        ),
        RepositoryProvider<AuthRemoteDataSource>(
          create: (_) => AuthRemoteDataSource(dio: dioClient.dio),
        ),
        RepositoryProvider<AuthLocalDataSource>(
          create: (_) => AuthLocalDataSource(storage: storage),
        ),
        RepositoryProvider<UserLocalDataSource>(
          create: (_) => UserLocalDataSource(),
        ),
        RepositoryProvider<CachedUserRepository>(
          create: (context) => CachedUserRepositoryImpl(
            localDataSource: context.read<UserLocalDataSource>(),
          ),
        ),
        RepositoryProvider<AuthRepository>(
          create: (context) => AuthRepositoryImpl(
            remoteDataSource: context.read<AuthRemoteDataSource>(),
            localDataSource: context.read<AuthLocalDataSource>(),
            cachedUserRepository: context.read<CachedUserRepository>(),
            userLocalDataSource: context.read<UserLocalDataSource>(),
          ),
        ),
        RepositoryProvider<UserRemoteDataSource>(
          create: (_) => UserRemoteDataSource(dio: dioClient.dio),
        ),
        RepositoryProvider<UserRepository>(
          create: (context) =>
              UserRepositoryImpl(remoteDataSource: context.read<UserRemoteDataSource>()),
        ),
        RepositoryProvider<UploadRemoteDataSource>(
          create: (_) => UploadRemoteDataSource(dio: dioClient.dio),
        ),
        RepositoryProvider<UploadRepository>(
          create: (context) =>
              UploadRepositoryImpl(remoteDataSource: context.read<UploadRemoteDataSource>()),
        ),
        RepositoryProvider<VideoRemoteDataSource>(
          create: (_) => VideoRemoteDataSource(dio: dioClient.dio),
        ),
        RepositoryProvider<VideoRepository>(
          create: (context) =>
              VideoRepositoryImpl(remoteDataSource: context.read<VideoRemoteDataSource>()),
        ),
        RepositoryProvider<GoalLocalDataSource>(
          create: (_) => GoalLocalDataSource(),
        ),
        RepositoryProvider<GoalRemoteDataSource>(
          create: (_) => GoalRemoteDataSource(dio: dioClient.dio),
        ),
        RepositoryProvider<GoalRepository>(
          create: (context) => GoalLocalRepositoryImpl(
            localDataSource: context.read<GoalLocalDataSource>(),
          ),
        ),
        RepositoryProvider<SubtaskLocalDataSource>(
          create: (_) => SubtaskLocalDataSource(),
        ),
        RepositoryProvider<SubtaskRemoteDataSource>(
          create: (_) => SubtaskRemoteDataSource(dio: dioClient.dio),
        ),
        RepositoryProvider<SubtaskRepository>(
          create: (context) => SubtaskRepositoryImpl(
            localDataSource: context.read<SubtaskLocalDataSource>(),
            remoteDataSource: context.read<SubtaskRemoteDataSource>(),
          ),
        ),
        RepositoryProvider<TaskLocalDataSource>(
          create: (context) => TaskLocalDataSource(
            subtaskLocal: context.read<SubtaskLocalDataSource>(),
          ),
        ),
        RepositoryProvider<TaskRemoteDataSource>(
          create: (_) => TaskRemoteDataSource(dio: dioClient.dio),
        ),
        RepositoryProvider<TaskRepository>(
          create: (context) => TaskLocalRepositoryImpl(
            localDataSource: context.read<TaskLocalDataSource>(),
          ),
        ),
        RepositoryProvider<SyncService>(
          create: (context) => SyncService(
            goalLocal: context.read<GoalLocalDataSource>(),
            taskLocal: context.read<TaskLocalDataSource>(),
            subtaskLocal: context.read<SubtaskLocalDataSource>(),
            goalRemote: context.read<GoalRemoteDataSource>(),
            taskRemote: context.read<TaskRemoteDataSource>(),
            subtaskRemote: context.read<SubtaskRemoteDataSource>(),
          ),
        ),
        RepositoryProvider<CheckAuthStatusUseCase>(
          create: (context) => CheckAuthStatusUseCase(context.read<AuthRepository>()),
        ),
        RepositoryProvider<LoginUseCase>(
          create: (context) => LoginUseCase(context.read<AuthRepository>()),
        ),
        RepositoryProvider<RegisterUseCase>(
          create: (context) => RegisterUseCase(context.read<AuthRepository>()),
        ),
        RepositoryProvider<LogoutUseCase>(
          create: (context) => LogoutUseCase(context.read<AuthRepository>()),
        ),
        RepositoryProvider<GetUsersUseCase>(
          create: (context) => GetUsersUseCase(context.read<UserRepository>()),
        ),
        RepositoryProvider<UploadImagesUseCase>(
          create: (context) => UploadImagesUseCase(context.read<UploadRepository>()),
        ),
        RepositoryProvider<GenerateCaptionUseCase>(
          create: (context) => GenerateCaptionUseCase(context.read<UploadRepository>()),
        ),
        RepositoryProvider<GenerateVideoUseCase>(
          create: (context) => GenerateVideoUseCase(context.read<VideoRepository>()),
        ),
        RepositoryProvider<GetGoalsUseCase>(
          create: (context) => GetGoalsUseCase(context.read<GoalRepository>()),
        ),
        RepositoryProvider<GetGoalByIdUseCase>(
          create: (context) => GetGoalByIdUseCase(context.read<GoalRepository>()),
        ),
        RepositoryProvider<CreateGoalUseCase>(
          create: (context) => CreateGoalUseCase(context.read<GoalRepository>()),
        ),
        RepositoryProvider<UpdateGoalUseCase>(
          create: (context) => UpdateGoalUseCase(context.read<GoalRepository>()),
        ),
        RepositoryProvider<DeleteGoalUseCase>(
          create: (context) => DeleteGoalUseCase(context.read<GoalRepository>()),
        ),
        RepositoryProvider<ToggleGoalCompletionUseCase>(
          create: (context) => ToggleGoalCompletionUseCase(context.read<GoalRepository>()),
        ),
        RepositoryProvider<GetTasksUseCase>(
          create: (context) => GetTasksUseCase(context.read<TaskRepository>()),
        ),
        RepositoryProvider<GetTaskByIdUseCase>(
          create: (context) => GetTaskByIdUseCase(context.read<TaskRepository>()),
        ),
        RepositoryProvider<CreateTaskUseCase>(
          create: (context) => CreateTaskUseCase(context.read<TaskRepository>()),
        ),
        RepositoryProvider<UpdateTaskUseCase>(
          create: (context) => UpdateTaskUseCase(context.read<TaskRepository>()),
        ),
        RepositoryProvider<DeleteTaskUseCase>(
          create: (context) => DeleteTaskUseCase(context.read<TaskRepository>()),
        ),
        RepositoryProvider<ToggleTaskCompletionUseCase>(
          create: (context) => ToggleTaskCompletionUseCase(context.read<TaskRepository>()),
        ),RepositoryProvider<GetTasksByGoalUseCase>(
          create: (context) => GetTasksByGoalUseCase(context.read<TaskRepository>()),
        ),
        RepositoryProvider<GetCachedUserUseCase>(
          create: (context) => GetCachedUserUseCase(context.read<CachedUserRepository>()),
        ),
        RepositoryProvider<LoadTasksHomeUseCase>(
          create: (context) => LoadTasksHomeUseCase(
            cachedUserRepository: context.read<CachedUserRepository>(),
            taskRepository: context.read<TaskRepository>(),
            goalRepository: context.read<GoalRepository>(),
          ),
        ),
        RepositoryProvider<FilterTasksForCategoryUseCase>(
          create: (_) => const FilterTasksForCategoryUseCase(),
        ),
        RepositoryProvider<LoadHomeDashboardUseCase>(
          create: (context) => LoadHomeDashboardUseCase(
            cachedUserRepository: context.read<CachedUserRepository>(),
            goalRepository: context.read<GoalRepository>(),
            taskRepository: context.read<TaskRepository>(),
          ),
        ),
        RepositoryProvider<MasterRemoteDataSource>(
          create: (_) => MasterRemoteDataSource(
            dio: dioClient.dio,
          ),
        ),

        RepositoryProvider<MasterRepository>(
          create: (context) => MasterRepositoryImpl(
            remoteDataSource: context.read<MasterRemoteDataSource>(),
          ),
        ),

        RepositoryProvider<GetPrioritiesUseCase>(
          create: (context) =>
              GetPrioritiesUseCase(
                context.read<MasterRepository>(),
              ),
        ),

        RepositoryProvider<GetTaskStatusesUseCase>(
          create: (context) =>
              GetTaskStatusesUseCase(
                context.read<MasterRepository>(),
              ),
        ),
        RepositoryProvider<ReminderLocalDataSource>(
          create: (_) => ReminderLocalDataSource(
            Hive.box<ReminderModel>('reminders'),
          ),
        ),

        RepositoryProvider<ReminderRepository>(
          create: (context) => ReminderRepositoryImpl(
            context.read<ReminderLocalDataSource>(),
          ),
        ),

        RepositoryProvider<AddReminderUseCase>(
          create: (context) =>
              AddReminderUseCase(
                context.read<ReminderRepository>(),
              ),
        ),

        RepositoryProvider<GetRemindersUseCase>(
          create: (context) =>
              GetRemindersUseCase(
                context.read<ReminderRepository>(),
              ),
        ),

        RepositoryProvider<UpdateReminderUseCase>(
          create: (context) =>
              UpdateReminderUseCase(
                context.read<ReminderRepository>(),
              ),
        ),

        RepositoryProvider<DeleteReminderUseCase>(
          create: (context) =>
              DeleteReminderUseCase(
                context.read<ReminderRepository>(),
              ),
        ),

        RepositoryProvider<GetSubtasksForTaskUseCase>(
          create: (context) => GetSubtasksForTaskUseCase(context.read<SubtaskRepository>()),
        ),
        RepositoryProvider<AddSubtaskUseCase>(
          create: (context) => AddSubtaskUseCase(context.read<SubtaskRepository>()),
        ),
        RepositoryProvider<ToggleSubtaskCompletionUseCase>(
          create: (context) => ToggleSubtaskCompletionUseCase(context.read<SubtaskRepository>()),
        ),
        RepositoryProvider<DeleteSubtaskUseCase>(
          create: (context) => DeleteSubtaskUseCase(context.read<SubtaskRepository>()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<SubtaskCubit>(
            create: (context) => SubtaskCubit(
              getSubtasksForTaskUseCase: context.read<GetSubtasksForTaskUseCase>(),
              addSubtaskUseCase: context.read<AddSubtaskUseCase>(),
              toggleSubtaskCompletionUseCase: context.read<ToggleSubtaskCompletionUseCase>(),
              deleteSubtaskUseCase: context.read<DeleteSubtaskUseCase>(),
            ),
          ),
          BlocProvider<AuthCubit>(
            create: (context) => AuthCubit(
              checkAuthStatusUseCase: context.read<CheckAuthStatusUseCase>(),
              loginUseCase: context.read<LoginUseCase>(),
              registerUseCase: context.read<RegisterUseCase>(),
              logoutUseCase: context.read<LogoutUseCase>(),
            )..checkAuthStatus(),
          ),
          BlocProvider<SyncCubit>(
            create: (context) => SyncCubit(
              syncService: context.read<SyncService>(),
              networkInfoService: context.read<NetworkInfoService>(),
              authCubit: context.read<AuthCubit>(),
            ),
          ),
          BlocProvider<UserCubit>(
            create: (context) => UserCubit(getUsersUseCase: context.read<GetUsersUseCase>()),
          ),
          BlocProvider<UploadCubit>(
            create: (context) => UploadCubit(
              uploadImagesUseCase: context.read<UploadImagesUseCase>(),
              generateCaptionUseCase: context.read<GenerateCaptionUseCase>(),
            ),
          ),
          BlocProvider<VideoCubit>(
            create: (context) =>
                VideoCubit(generateVideoUseCase: context.read<GenerateVideoUseCase>()),
          ),
          BlocProvider<GoalCubit>(
            create: (context) => GoalCubit(
              getGoalsUseCase: context.read<GetGoalsUseCase>(),
              getGoalByIdUseCase: context.read<GetGoalByIdUseCase>(),
              createGoalUseCase: context.read<CreateGoalUseCase>(),
              updateGoalUseCase: context.read<UpdateGoalUseCase>(),
              deleteGoalUseCase: context.read<DeleteGoalUseCase>(),
              toggleGoalCompletionUseCase: context.read<ToggleGoalCompletionUseCase>(),
            ),
          ),
          BlocProvider<TaskCubit>(
            create: (context) => TaskCubit(
              getTasksUseCase: context.read<GetTasksUseCase>(),
              createTaskUseCase: context.read<CreateTaskUseCase>(),
              updateTaskUseCase: context.read<UpdateTaskUseCase>(),
              deleteTaskUseCase: context.read<DeleteTaskUseCase>(),
              toggleTaskCompletionUseCase: context.read<ToggleTaskCompletionUseCase>(),
           getTasksByGoalUseCase: context.read<GetTasksByGoalUseCase>(),

            ),
          ),
          BlocProvider<TasksHomeCubit>(
            create: (context) => TasksHomeCubit(
              loadTasksHomeUseCase: context.read<LoadTasksHomeUseCase>(),
              filterTasksForCategoryUseCase: context.read<FilterTasksForCategoryUseCase>(),
            ),
          ),
          BlocProvider<ProfileCubit>(
            create: (context) => ProfileCubit(
              getCachedUserUseCase: context.read<GetCachedUserUseCase>(),
            ),
          ),

          BlocProvider<HomeCubit>(
            create: (context) => HomeCubit(
              loadHomeDashboardUseCase:
              context.read<LoadHomeDashboardUseCase>(),
            ),
          ),
          BlocProvider<MasterCubit>(
            create: (context) => MasterCubit(
              getPrioritiesUseCase: context.read<GetPrioritiesUseCase>(),
              getTaskStatusesUseCase: context.read<GetTaskStatusesUseCase>(),
            ),
          ),
          BlocProvider<ReminderCubit>(
            create: (context) => ReminderCubit(
              addReminderUseCase: context.read<AddReminderUseCase>(),
              getRemindersUseCase: context.read<GetRemindersUseCase>(),
              updateReminderUseCase: context.read<UpdateReminderUseCase>(),
              deleteReminderUseCase: context.read<DeleteReminderUseCase>(),
            ),
          ),
          BlocProvider<SearchCubit>(
            create: (context) => SearchCubit(
              goalRepository: context.read<GoalRepository>(),
              taskRepository: context.read<TaskRepository>(),
            ),
          ),
        ],
        child: const AppView(),
      ),
    );
  }
}
