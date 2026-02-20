import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_task_management/const/colors.dart';
import 'package:smart_task_management/screens/auth/login_screen.dart';
import 'package:smart_task_management/controllers/task_controller.dart';
import 'package:smart_task_management/widgets/custom_textfield.dart';
import 'package:smart_task_management/widgets/custom_button.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardScreen extends StatefulWidget {
  final String userName;
  const DashboardScreen({super.key, this.userName = "User"});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  final TaskController _taskCtrl = Get.put(TaskController());

  String statusTextFromTag(String? tag) {
    if (tag == null || tag.isEmpty) return 'Assigned';
    return tag[0].toUpperCase() + tag.substring(1);
  }

  Color statusColorFromTag(String? tag) {
    if (tag == null || tag.isEmpty) return Colors.purple;
    final t = tag.toLowerCase();
    if (t == 'completed') return Colors.green;
    if (t == 'progress') return Colors.blue;
    if (t == 'pending') return Colors.orange;
    return Colors.purple;
  }

  Color priorityColorString(String p) {
    switch (p.toLowerCase()) {
      case 'low':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'high':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void showCreateTaskDialog() {
    final titleController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String selectedPriority = 'medium';

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "",
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, __, ___) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: StatefulBuilder(
                builder: (context, setModalState) {
                  return Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            const Spacer(),
                            InkWell(
                              onTap: () => Get.back(),
                              child: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.add_task_rounded,
                            color: AppColors.primary,
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          "Create Task",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Tag auto: Assigned",
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: titleController,
                          hintText: 'Task name',
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return "Task name required";
                            }
                            if (v.trim().length < 3) {
                              return "Minimum 3 characters";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: DropdownButton<String>(
                            value: selectedPriority,
                            isExpanded: true,
                            underline: const SizedBox(),
                            items: ['low', 'medium', 'high'].map((e) {
                              return DropdownMenuItem(
                                value: e,
                                child: Text(
                                  "Priority: ${e[0].toUpperCase()}${e.substring(1)}",
                                ),
                              );
                            }).toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setModalState(() => selectedPriority = v);
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        Obx(() {
                          return CustomButton(
                            text: _taskCtrl.isLoading.value
                                ? "Adding..."
                                : "Add Task",
                            isLoading: _taskCtrl.isLoading.value,
                            onPressed: () async {
                              if (!formKey.currentState!.validate()) return;
                              final success = await _taskCtrl.addTask(
                                taskName: titleController.text.trim(),
                                priority: selectedPriority,
                              );
                              if (success) Get.back();
                            },
                          );
                        }),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, __, child) {
        return Transform.scale(
          scale: Curves.easeOutBack.transform(anim.value),
          child: Opacity(opacity: anim.value, child: child),
        );
      },
    );
  }

  void showEditDialog(int index) {
    final item = _taskCtrl.tasks[index];
    String selected = item.tag ?? 'assigned';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    "Update Task Status",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...['assigned', 'progress', 'pending', 'completed'].map((s) {
                    final active = selected == s;
                    return GestureDetector(
                      onTap: () => setModalState(() => selected = s),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: active
                              ? statusColorFromTag(s).withOpacity(0.14)
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: active
                                ? statusColorFromTag(s)
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 6,
                              backgroundColor: statusColorFromTag(s),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              s[0].toUpperCase() + s.substring(1),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        await _taskCtrl.updateTask(
                          taskId: item.taskId,
                          tag: selected,
                        );
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Save Changes",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ✅ FIX: summaryCard fully reactive
  Widget summaryCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Smart Overview",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                // ✅ Single Obx for both counts
                Obx(
                  () => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Total Tasks: ${_taskCtrl.tasks.length}",
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Completed: ${_taskCtrl.tasks.where((e) => (e.tag ?? '') == 'completed').length}",
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.insights_rounded, color: Colors.white, size: 34),
        ],
      ),
    );
  }

  Widget taskTile(item, int index) {
    final taskId = item.taskId as String;
    final title = item.taskName as String;
    final priorityStr = item.priority as String;
    final tag = item.tag as String?;

    return Dismissible(
      key: ValueKey(taskId), // ✅ FIX: sirf taskId, index nahi
      direction: DismissDirection.startToEnd,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.green,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerLeft,
        child: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text(
              "Mark Completed",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      confirmDismiss: (_) async {
        await _taskCtrl.updateTask(taskId: taskId, tag: 'completed');
        return false;
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 6,
              height: 58,
              decoration: BoxDecoration(
                color: statusColorFromTag(tag),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 8,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColorFromTag(tag).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          statusTextFromTag(tag),
                          style: TextStyle(
                            color: statusColorFromTag(tag),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: priorityColorString(
                            priorityStr,
                          ).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          priorityStr[0].toUpperCase() +
                              priorityStr.substring(1),
                          style: TextStyle(
                            color: priorityColorString(priorityStr),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == "edit") {
                  showEditDialog(index);
                } else {
                  _taskCtrl.deleteTask(item.taskId as String);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: "edit", child: Text("Update Status")),
                PopupMenuItem(value: "delete", child: Text("Delete")),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: showCreateTaskDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // ✅ FIX: profileName reactive
                  Expanded(
                    child: Obx(
                      () => Text(
                        "Hey, ${_taskCtrl.profileName.value.isNotEmpty ? _taskCtrl.profileName.value : widget.userName}",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      await Supabase.instance.client.auth.signOut();
                      Get.off(() => const LoginScreen());
                    },
                    icon: const Icon(Icons.logout, size: 18),
                    label: const Text("Logout"),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              summaryCard(),
              const SizedBox(height: 14),
              Expanded(
                child: Obx(() {
                  final list = _taskCtrl.tasks;
                  if (list.isEmpty) {
                    return Center(
                      child: Text(
                        "No tasks yet.\nTap + to create one",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                    );
                  }
                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: list.length,
                    itemBuilder: (_, i) => taskTile(list[i], i),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
