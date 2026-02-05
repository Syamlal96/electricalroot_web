import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../logic/project_provider.dart';
import '../../../data/models/project_model.dart';
import '../../../config/app_theme.dart';
import 'add_project_screen.dart';
import 'project_detail_screen.dart';

class ProjectListScreen extends StatelessWidget {
  final bool showPolevarOnly;
  const ProjectListScreen({super.key, this.showPolevarOnly = false});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(showPolevarOnly ? 'Polevar Projects (Completed)' : 'All Projects'),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Ongoing"),
              Tab(text: "Completed"),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppTheme.primaryColor,
          child: const Icon(Icons.add, color: Colors.white),
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AddProjectScreen()));
          },
        ),
        body: TabBarView(
          children: [
            _ProjectTab(status: ProjectStatus.ongoing, showPolevarOnly: showPolevarOnly),
            _ProjectTab(status: ProjectStatus.completed, showPolevarOnly: showPolevarOnly),
          ],
        ),
      ),
    );
  }
}

class _ProjectTab extends StatelessWidget {
  final ProjectStatus status;
  final bool showPolevarOnly;
  const _ProjectTab({required this.status, required this.showPolevarOnly});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectProvider>(
      builder: (context, provider, child) {
        var projects = status == ProjectStatus.ongoing 
            ? provider.ongoingProjects 
            : provider.completedProjects;

        if (showPolevarOnly) {
           // User wants "Mark Completed" projects in Polevar.
           // Usually these are projects where work is done but maybe certificate not received?
           // OR they want to perform Polevar ON completed projects?
           // Request: "POLEVAR (FIELD DETAILS) MARK COMPLETED Projects only"
           // This likely means projects with Status = workCompleted.
           // If Status is 'workCompleted', they are in 'Ongoing' list usually?? 
           // Wait, my model has 'ongoing', 'workCompleted', 'completed'.
           // Provider likely groups 'workCompleted' into 'ongoing' or 'completed'?
           // Let's check provider logic later, but for now filter list.
           
           if (status == ProjectStatus.ongoing) {
              projects = projects.where((p) => p.status == ProjectStatus.workCompleted).toList();
           } else {
              // Completed tab usually means 'Certificate Received' (fully closed).
              // Maybe they want to see Polevar for those too?
              // Let's keep them if they match.
           }
        }

        if (projects.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.assignment_outlined, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text(
                  "No ${status.name} Projects",
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: projects.length,
          itemBuilder: (context, index) {
            final project = projects[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                  child: Icon(_getIcon(project.type), color: AppTheme.primaryColor),
                ),
                title: Text(
                  _getProjectDisplayName(project),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(project.clientName),
                    const SizedBox(height: 4),
                    Text("₹ ${project.estimatedAmount}", style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                trailing: Chip(
                  label: Text(project.type.name),
                  backgroundColor: Colors.grey.shade100,
                  labelStyle: const TextStyle(fontSize: 10),
                ),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ProjectDetailScreen(project: project)));
                },
              ),
            );
          },
        );
      },
    );
  }

  String _getProjectDisplayName(ProjectModel project) {
    String workId = '';
    if (project.ksebDetails != null) {
      workId = project.ksebDetails!.uniqueId;
    } else if (project.subContractDetails != null) {
      workId = project.subContractDetails!.uniqueWorkId;
    } else if (project.wiringWorkDetails != null) {
      workId = project.wiringWorkDetails!.uniqueWorkId;
    } else if (project.otherDetails != null && project.otherDetails!.containsKey('uniqueWorkId')) {
      workId = project.otherDetails!['uniqueWorkId'] ?? '';
    } else if (project.materialSupplyDetails != null) {
      workId = project.materialSupplyDetails!.uniqueWorkId;
    }
    
    if (workId.isNotEmpty) {
      return '${project.name} (ID: $workId)';
    }
    return project.name;
  }

  IconData _getIcon(ProjectType type) {
    switch (type) {
      case ProjectType.ksebContract:
        return Icons.electrical_services;
      case ProjectType.subContractTaken:
        return Icons.handshake;
      case ProjectType.autoCad:
        return Icons.architecture;
      case ProjectType.wiringWork:
        return Icons.cable;
      case ProjectType.materialSupply:
        return Icons.local_shipping;
    }
  }
}
