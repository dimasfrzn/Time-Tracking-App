import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:collection/collection.dart';
import 'package:intl/intl.dart';
import '../providers/time_entry_provider.dart';
import '../models/time_entry.dart';
import 'add_time_entry_screen.dart';
import 'project_management_screen.dart';
import 'task_management_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Time Tracking'),
          backgroundColor: const Color(0xFF3E8E7E),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            indicatorColor: Colors.amber,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'All Entries'),
              Tab(text: 'Grouped by Projects'),
            ],
          ),
        ),
        drawer: Drawer(
          child: Column(
            children: [
              const DrawerHeader(
                decoration: BoxDecoration(color: Color(0xFF3E8E7E)),
                child: Center(
                  child: Text(
                    'Menu',
                    style: TextStyle(color: Colors.white, fontSize: 24),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.folder, color: Colors.black87),
                title: const Text('Projects'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProjectManagementScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.assignment, color: Colors.black87),
                title: const Text('Tasks'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TaskManagementScreen()),
                  );
                },
              ),
            ],
          ),
        ),
        body: Consumer<TimeEntryProvider>(
          builder: (context, provider, child) {
            if (provider.entries.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.hourglass_empty, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'No time entries yet!',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Tap the + button to add your first entry.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            return TabBarView(
              children: [
                // Tab 1: All Entries
                ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: provider.entries.length,
                  itemBuilder: (context, index) {
                    final entry = provider.entries[index];
                    final projectName = provider.getProjectNameById(entry.projectId);
                    final taskName = provider.getTaskNameById(entry.taskId);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(
                          '$projectName - $taskName',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF3E8E7E)),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total Time: ${entry.totalTime} hours'),
                            Text('Date: ${DateFormat('MMM dd, yyyy').format(entry.date)}'),
                            if (entry.notes.isNotEmpty) Text('Note: ${entry.notes}'),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => provider.deleteTimeEntry(entry.id),
                        ),
                      ),
                    );
                  },
                ),

                // Tab 2: Grouped by Projects
                _buildGroupedList(provider),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFFF4C542),
          foregroundColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddTimeEntryScreen()),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildGroupedList(TimeEntryProvider provider) {
    final grouped = groupBy<TimeEntry, String>(provider.entries, (e) => e.projectId);

    return ListView(
      padding: const EdgeInsets.all(12),
      children: grouped.entries.map((group) {
        final projectName = provider.getProjectNameById(group.key);
        final entries = group.value;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  projectName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3E8E7E),
                  ),
                ),
                const Divider(),
                ...entries.map((e) {
                  final taskName = provider.getTaskNameById(e.taskId);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '- $taskName: ${e.totalTime} hours (${DateFormat('MMM dd, yyyy').format(e.date)})',
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}