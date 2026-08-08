import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/goal_cubit.dart';
import '../cubit/goal_state.dart';
import '../screens/goal_details_screen.dart';



class CreateGoalBottomSheet extends StatefulWidget {
  const CreateGoalBottomSheet({super.key});

  @override
  State<CreateGoalBottomSheet> createState() =>
      _CreateGoalBottomSheetState();
}

class _CreateGoalBottomSheetState
    extends State<CreateGoalBottomSheet> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedColor = 'blue';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GoalCubit, GoalState>(
      listener: (context, state) {
        if (state.status == GoalStatus.error && state.errorMessage.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage),
            ),
          );
          return;
        }

        if (state.status == GoalStatus.success) {
          final createdGoal = state.createdGoal;
          Navigator.pop(context);

          if (createdGoal != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GoalDetailsScreen(
                  goal: createdGoal,
                ),
              ),
            );
          }
        }
      },
      builder: (context, state) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Center(
                      child: Text(
                        'Create Goal',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Goal Title',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter goal title';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Goal Color',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 10,
                      children: [
                        _colorItem(Colors.blue, 'blue'),
                        _colorItem(Colors.green, 'green'),
                        _colorItem(Colors.orange, 'orange'),
                        _colorItem(Colors.red, 'red'),
                        _colorItem(Colors.purple, 'purple'),
                      ],
                    ),

                    const SizedBox(height: 30),

                    Row(
                      children: [

                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text('Cancel'),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: ElevatedButton(
                            onPressed: state.status == GoalStatus.loading
                                ? null
                                : ()  {
                              if (!_formKey.currentState!
                                  .validate()) {
                                return;
                              }

                                     context
                                  .read<GoalCubit>()
                                  .createGoal(  color: _selectedColor,
                                title:
                                _titleController.text.trim(),
                                description:
                                _descriptionController.text
                                    .trim(),
                              );


                            },
                            child: state.status ==
                                GoalStatus.loading
                                ? const SizedBox(
                              height: 18,
                              width: 18,
                              child:
                              CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                                : const Text('Create'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _colorItem(Color color, String value) {
    final selected = _selectedColor == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedColor = value;
        });
      },
      child: CircleAvatar(
        radius: selected ? 18 : 16,
        backgroundColor: color,
        child: selected
            ? const Icon(
          Icons.check,
          color: Colors.white,
        )
            : null,
      ),
    );
  }
}