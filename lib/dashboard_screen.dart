import 'package:debugging_task/task_provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _controller = TextEditingController();
  int selectedPriority = 0;

  @override
  void initState() {
    super.initState();

    final provider = Provider.of<TaskProvider>(context, listen: false);
    provider.loadTasks();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 50) {
        provider.loadTasks(); // ISSUE: repeated calls
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Advanced Task Manager")),
      body: Column(
        children: [
          _buildControls(),
          _buildInput(),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            DropdownButton(
              value: provider.filter,
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All')),
                DropdownMenuItem(value: 'completed', child: Text('Completed')),
              ],
              onChanged: (val) {
                provider.changeFilter(val.toString());
              },
            ),
            DropdownButton(
              value: provider.sort,
              items: const [
                DropdownMenuItem(value: 'time', child: Text('Time')),
                DropdownMenuItem(value: 'priority', child: Text('Priority')),
              ],
              onChanged: (val) {
                provider.changeSort(val.toString());
              },
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                provider.refresh();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildInput() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(hintText: "Enter task"),
            ),
          ),
          DropdownButton<int>(
            value: selectedPriority,
            items: const [
              DropdownMenuItem(value: 0, child: Text('Low')),
              DropdownMenuItem(value: 1, child: Text('Medium')),
              DropdownMenuItem(value: 2, child: Text('High')),
            ],
            onChanged: (val) {
              setState(() {
                selectedPriority = val!;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              final text = _controller.text;
              if (text.isNotEmpty) {
                Provider.of<TaskProvider>(
                  context,
                  listen: false,
                ).addTask(text, selectedPriority);
                _controller.clear();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        return ListView.builder(
          controller: _scrollController,
          itemCount: provider.filteredTasks.length,
          itemBuilder: (context, index) {
            final task = provider.filteredTasks[index];

            return Card(
              child: ListTile(
                title: Text(task.title),
                subtitle: Text(task.createdAt.toString()),
                leading: CircleAvatar(child: Text(task.priority.toString())),
                trailing: Checkbox(
                  value: task.completed,
                  onChanged: (_) {
                    provider.toggleTask(task);
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}
