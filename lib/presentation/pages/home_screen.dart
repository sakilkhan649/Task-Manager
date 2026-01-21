import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/task_bloc.dart';
import '../blocs/task_event.dart';
import '../blocs/task_state.dart';
import '../providers/theme_provider.dart';
import '../widgets/task_tile.dart';
import 'add_task_screen.dart';
import '../../core/app_theme.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Function to show the "Add Task" screen as a bottom sheet.
  void _showAddTaskSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddTaskScreen(),
    ).then((_) {
      // Refreshing? Bloc handles the state, no manual refresh needed here.
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // SliverAppBar with a gradient and theme toggle
          SliverAppBar(
            title: Text(
              'My Tasks',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white // For dark mode, use white text color
                    : Colors.black, // For light mode, use black text color
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                onPressed: () {
                  final themeProvider = Provider.of<ThemeProvider>(
                    context,
                    listen: false,
                  );
                  themeProvider.toggleTheme(
                    themeProvider.themeMode == ThemeMode.light,
                  );
                },
                icon: Icon(
                  Theme.of(context).brightness == Brightness.dark
                      ? Icons.light_mode
                      : Icons.dark_mode,
                ),
              ),
            ],
            expandedHeight: 200, // Maximum height of the app bar when expanded
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).primaryColor.withOpacity(0.1),
                      Theme.of(context).scaffoldBackgroundColor,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),

          // Filter Chips Section
          SliverToBoxAdapter(child: _buildFilterChips(context)),

          // BlocBuilder to handle task loading, displaying, and errors
          BlocBuilder<TaskBloc, TaskState>(builder: (context, state) {
            if (state.status == TaskStatus.loading) {
              return const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (state.status == TaskStatus.failure) {
              return const SliverFillRemaining(
                child: Center(child: Text("Error loading tasks")),
              );
            }

            // If no tasks found
            if (state.filteredTasks.isEmpty) {
              return SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.task,
                        size: 64,
                        color: Colors.grey.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "No tasks found",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Displaying task list using SliverList
            return SliverList(
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  final task = state.filteredTasks[index];
                  return Dismissible(
                    key: Key(task.id),
                    background: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 32),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) {
                      context.read<TaskBloc>().add(DeleteTask(task.id));
                    },
                    child: TaskTile(
                      task: task,
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (ctx) => AddTaskScreen(task: task),
                        );
                      },
                    ),
                  );
                },
                childCount: state.filteredTasks.length,
              ),
            );
          }),
          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ),
      // Floating Action Button to add a new task
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: AppColors.primaryGradient,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryGradient.colors.first.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () => _showAddTaskSheet(context),
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  // Build the filter chips used to filter tasks
  Widget _buildFilterChips(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          return Row(
            children: TaskFilter.values.map((filter) {
              final isSelected = state.filter == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(filter.name.toUpperCase()),
                  selected: isSelected,
                  onSelected: (_) {
                    context.read<TaskBloc>().add(FilterTasks(filter));
                  },
                  backgroundColor: Theme.of(context).cardColor,
                  selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
                  checkmarkColor: Theme.of(context).primaryColor,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? Theme.of(context).primaryColor
                        : Theme.of(context).hintColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : Colors.transparent,
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
