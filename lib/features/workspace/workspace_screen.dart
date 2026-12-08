import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_utils.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/layout.dart';
import '../../core/widgets/section_header.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../common/app_menu.dart';

class WorkspaceScreen extends StatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
  int _tab = 0;
  int _taskFilter = 0;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: store.isStaff
              ? Column(
                  children: [
                    ContentWidth(
                      maxWidth: 1040,
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                      child: Row(
                        children: [
                          RoundAction(
                            icon:
                                Directionality.of(context) == TextDirection.rtl
                                ? Icons.arrow_forward_rounded
                                : Icons.arrow_back_rounded,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.t('workspaceTitle'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.4,
                                      ),
                                ),
                                Text(
                                  l10n.t('workspaceSubtitle'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          RoleBadge(
                            role: store.role,
                            label: l10n.role(store.role),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 28),
                        child: ContentWidth(
                          maxWidth: 1040,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _Kpi(
                                      icon: Icons.assignment_rounded,
                                      value:
                                          '${store.tasks.where((t) => t.status != TaskStatus.done).length}',
                                      label: l10n.t('openTasks'),
                                      color: AppColors.amber,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _Kpi(
                                      icon: Icons.folder_copy_rounded,
                                      value:
                                          '${store.projects.where((p) => p.status == 'active').length}',
                                      label: l10n.t('activeProjects'),
                                      color: AppColors.cyan,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _Kpi(
                                      icon: Icons.folder_rounded,
                                      value: '${store.files.length}',
                                      label: l10n.t('deliverables'),
                                      color: AppColors.emerald,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              _TabBar(
                                labels: [
                                  l10n.t('tasksTab'),
                                  l10n.t('projectsTab'),
                                  l10n.t('filesTab'),
                                  l10n.t('activityTab'),
                                ],
                                index: _tab,
                                onChanged: (value) =>
                                    setState(() => _tab = value),
                              ),
                              const SizedBox(height: 16),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 240),
                                child: switch (_tab) {
                                  0 => _TasksTab(
                                    key: const ValueKey('tasks'),
                                    filter: _taskFilter,
                                    onFilter: (value) =>
                                        setState(() => _taskFilter = value),
                                  ),
                                  1 => const _ProjectsTab(
                                    key: ValueKey('projects'),
                                  ),
                                  2 => const _FilesTab(key: ValueKey('files')),
                                  _ => const _ActivityTab(
                                    key: ValueKey('activity'),
                                  ),
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : Center(
                  child: ContentWidth(
                    child: GlassCard(
                      padding: const EdgeInsets.all(26),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary.withValues(alpha: 0.12),
                              border: Border.all(
                                color: AppColors.primary.withValues(
                                  alpha: 0.28,
                                ),
                              ),
                            ),
                            child: const Icon(
                              Icons.lock_rounded,
                              color: AppColors.primaryBright,
                              size: 34,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.t('workspaceGateTitle'),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.t('workspaceGateBody'),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.textMuted,
                                  height: 1.6,
                                ),
                          ),
                          const SizedBox(height: 18),
                          GradientButton(
                            label: l10n.t('unlockStaff'),
                            icon: Icons.groups_rounded,
                            expand: true,
                            onPressed: () async {
                              await store.setRole(UserRole.member);
                              if (!context.mounted) return;
                              showAppSnack(context, l10n.role(UserRole.member));
                            },
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => showPersonaSheet(context),
                            child: Text(l10n.t('switchPersona')),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 12),
      radius: 17,
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: AppColors.textMuted, fontSize: 8.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final selected = index == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primary.withValues(alpha: 0.18)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? AppColors.primaryBright
                        : AppColors.textMuted,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _TasksTab extends StatelessWidget {
  const _TasksTab({super.key, required this.filter, required this.onFilter});

  final int filter;
  final ValueChanged<int> onFilter;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final filters = [
      l10n.t('all'),
      l10n.taskStatus(TaskStatus.todo),
      l10n.taskStatus(TaskStatus.inProgress),
      l10n.taskStatus(TaskStatus.review),
      l10n.taskStatus(TaskStatus.done),
    ];
    final statuses = [
      null,
      TaskStatus.todo,
      TaskStatus.inProgress,
      TaskStatus.review,
      TaskStatus.done,
    ];
    final tasks = filter == 0
        ? store.tasks
        : store.tasks.where((task) => task.status == statuses[filter]).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.t('tasksBoard'),
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            FilledButton.icon(
              onPressed: () => _showAddTask(context),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: Text(l10n.t('addTask')),
            ),
          ],
        ),
        const SizedBox(height: 9),
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: filters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final selected = filter == index;
              return ChoiceChip(
                label: Text(filters[index]),
                selected: selected,
                onSelected: (_) => onFilter(index),
                showCheckmark: false,
                labelStyle: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? AppColors.primaryBright
                      : AppColors.textMuted,
                ),
                selectedColor: AppColors.primary.withValues(alpha: 0.15),
                backgroundColor: Colors.white.withValues(alpha: 0.03),
                side: BorderSide(
                  color: selected
                      ? AppColors.primary.withValues(alpha: 0.35)
                      : Colors.white.withValues(alpha: 0.06),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 11),
        if (tasks.isEmpty)
          Text(
            l10n.t('noData'),
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.textMuted),
          )
        else
          ...tasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _TaskTile(task: task),
            ),
          ),
      ],
    );
  }

  Future<void> _showAddTask(BuildContext context) async {
    await showAppSheet<void>(context, child: const _AddTaskSheet());
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task});

  final WorkspaceTask task;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final color = AppUtils.taskColor(task.status);
    final department = store.departments
        .where((dept) => dept.id == task.departmentId)
        .toList();
    final overdue =
        task.status != TaskStatus.done && task.dueDate.isBefore(DateTime.now());

    return GlassCard(
      padding: const EdgeInsets.all(14),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  task.status == TaskStatus.done
                      ? Icons.check_rounded
                      : Icons.assignment_rounded,
                  color: color,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.textMuted, height: 1.5),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<TaskStatus>(
                tooltip: l10n.t('taskStatus'),
                color: AppColors.cardRaised,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: AppColors.outline.withValues(alpha: 0.7),
                  ),
                ),
                onSelected: (status) {
                  store.updateTaskStatus(task.id, status);
                  showAppSnack(context, l10n.t('taskUpdated'));
                },
                itemBuilder: (context) => TaskStatus.values
                    .map(
                      (status) => PopupMenuItem<TaskStatus>(
                        value: status,
                        child: Row(
                          children: [
                            Icon(
                              Icons.circle,
                              size: 10,
                              color: AppUtils.taskColor(status),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.taskStatus(status),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                child: StatusChip(
                  labelAr: l10n.taskStatus(task.status),
                  labelEn: l10n.taskStatus(task.status),
                  color: color,
                  icon: Icons.keyboard_arrow_down_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              AppAvatar(
                name: task.assignee,
                size: 22,
                colorIndex: task.assignee.length % 8,
              ),
              const SizedBox(width: 5),
              Text(
                task.assignee,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
              if (department.isNotEmpty) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    department.first.name(store.language),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: AppColors.textFaint, fontSize: 9.5),
                  ),
                ),
              ],
              const Spacer(),
              PriorityChip(
                priority: task.priority,
                label: l10n.priority(task.priority),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.schedule_rounded,
                size: 12,
                color: overdue ? AppColors.rose : AppColors.textFaint,
              ),
              const SizedBox(width: 3),
              Text(
                l10n.shortDate(task.dueDate),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: overdue ? AppColors.rose : AppColors.textMuted,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddTaskSheet extends StatefulWidget {
  const _AddTaskSheet();

  @override
  State<_AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<_AddTaskSheet> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _assignee;
  String? _departmentId;
  TaskPriority _priority = TaskPriority.medium;
  int _dueDays = 4;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    _departmentId ??= store.departments.first.id;
    _assignee ??= store.team.first.nameAr;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.t('addTask'),
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(labelText: l10n.t('taskTitle')),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: InputDecoration(labelText: l10n.t('taskDescription')),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _assignee,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.t('assignee')),
            items: store.team
                .map(
                  (member) => DropdownMenuItem<String>(
                    value: member.nameAr,
                    child: Text(
                      member.name(store.language),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _assignee = value),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _departmentId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.t('department')),
            items: store.departments
                .map(
                  (department) => DropdownMenuItem<String>(
                    value: department.id,
                    child: Text(
                      department.name(store.language),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _departmentId = value),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.t('priority'),
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: TaskPriority.values
                .map(
                  (priority) => ChoiceChip(
                    label: Text(l10n.priority(priority)),
                    selected: _priority == priority,
                    onSelected: (_) => setState(() => _priority = priority),
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontSize: 10,
                      color: _priority == priority
                          ? AppUtils.priorityColor(priority)
                          : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                    selectedColor: AppUtils.priorityColor(priority)
                        .withValues(alpha: 0.14),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.t('dueDate'),
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 6,
            children: [2, 4, 7, 14]
                .map(
                  (days) => ChoiceChip(
                    label: Text(
                      '$days ${l10n.t('relativeDays').replaceAll('{n}', '').trim()}',
                    ),
                    selected: _dueDays == days,
                    onSelected: (_) => setState(() => _dueDays = days),
                    showCheckmark: false,
                    labelStyle: const TextStyle(fontSize: 10),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 18),
          GradientButton(
            label: l10n.t('createTask'),
            icon: Icons.add_task_rounded,
            expand: true,
            onPressed: () {
              if (_titleController.text.trim().isEmpty) {
                showAppSnack(context, l10n.t('fillRequired'), error: true);
                return;
              }
              store.addTask(
                title: _titleController.text,
                description: _descriptionController.text,
                assignee: _assignee ?? store.team.first.nameAr,
                departmentId: _departmentId ?? store.departments.first.id,
                priority: _priority,
                status: TaskStatus.todo,
                dueDate: DateTime.now().add(Duration(days: _dueDays)),
              );
              Navigator.of(context).pop();
              showAppSnack(context, l10n.t('taskCreated'));
            },
          ),
        ],
      ),
    );
  }
}

class _ProjectsTab extends StatelessWidget {
  const _ProjectsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.t('activeProjects')),
        const SizedBox(height: 10),
        ...store.projects.map(
          (project) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ProjectTile(project: project),
          ),
        ),
      ],
    );
  }
}

class _ProjectTile extends StatelessWidget {
  const _ProjectTile({required this.project});

  final WorkspaceProject project;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    final tone = AppUtils.toneColor(project.colorIndex);

    return GlassCard(
      padding: const EdgeInsets.all(15),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppUtils.toneGradient(project.colorIndex),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.rocket_launch_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.title,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      project.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              MetaChip(
                label: '${(project.progress * 100).round()}%',
                color: tone,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 11),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: project.progress,
              minHeight: 6,
              backgroundColor: AppColors.outlineSoft,
              valueColor: AlwaysStoppedAnimation(tone),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              AvatarStack(
                names: project.members,
                colors: const [0, 1, 2, 4],
                size: 24,
                max: 4,
              ),
              const SizedBox(width: 8),
              Text(
                '${project.members.length} ${l10n.t('members')}',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.textMuted, fontSize: 9.5),
              ),
              const Spacer(),
              Icon(
                Icons.schedule_rounded,
                size: 12,
                color: AppColors.textFaint,
              ),
              const SizedBox(width: 3),
              Text(
                l10n.shortDate(project.dueDate),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AppColors.textMuted, fontSize: 9),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  store.updateProjectProgress(
                    project.id,
                    (project.progress + 0.1).clamp(0, 1),
                  );
                  showAppSnack(context, l10n.t('progressUpdated'));
                },
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    '+10%',
                    style: const TextStyle(
                      fontSize: 9,
                      color: AppColors.primaryBright,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilesTab extends StatelessWidget {
  const _FilesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.t('filesTitle'),
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            FilledButton.icon(
              onPressed: () => _showAddFile(context),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.upload_file_rounded, size: 17),
              label: Text(l10n.t('attachFile')),
            ),
          ],
        ),
        const SizedBox(height: 11),
        ...store.files.map(
          (file) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: const EdgeInsets.all(13),
              radius: 17,
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      AppUtils.fileIcon(file.kind),
                      color: AppColors.primaryBright,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          file.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${l10n.fileKind(file.kind)} · ${file.sizeLabel} · ${file.uploadedBy}',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.textMuted,
                                fontSize: 9,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        showAppSnack(context, l10n.t('fileDownloading')),
                    icon: const Icon(Icons.download_rounded, size: 19),
                    color: AppColors.cyan,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showAddFile(BuildContext context) async {
    await showAppSheet<void>(context, child: const _AddFileSheet());
  }
}

class _AddFileSheet extends StatefulWidget {
  const _AddFileSheet();

  @override
  State<_AddFileSheet> createState() => _AddFileSheetState();
}

class _AddFileSheetState extends State<_AddFileSheet> {
  final _nameController = TextEditingController();
  FileKind _kind = FileKind.document;
  String? _departmentId;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    _departmentId ??= store.departments.first.id;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.t('attachFile'),
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(hintText: l10n.t('attachFileHint')),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _departmentId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.t('department')),
            items: store.departments
                .map(
                  (department) => DropdownMenuItem<String>(
                    value: department.id,
                    child: Text(
                      department.name(store.language),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _departmentId = value),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: FileKind.values
                .map(
                  (kind) => ChoiceChip(
                    label: Text(l10n.fileKind(kind)),
                    selected: _kind == kind,
                    onSelected: (_) => setState(() => _kind = kind),
                    showCheckmark: false,
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 18),
          GradientButton(
            label: l10n.t('save'),
            icon: Icons.upload_rounded,
            expand: true,
            onPressed: () {
              if (_nameController.text.trim().isEmpty) {
                showAppSnack(context, l10n.t('fillRequired'), error: true);
                return;
              }
              store.addFile(
                name: _nameController.text,
                kind: _kind,
                departmentId: _departmentId ?? store.departments.first.id,
              );
              Navigator.of(context).pop();
              showAppSnack(context, l10n.t('fileAttached'));
            },
          ),
        ],
      ),
    );
  }
}

class _ActivityTab extends StatelessWidget {
  const _ActivityTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final l10n = store.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: l10n.t('activityTitle'),
          subtitle: l10n.t('activitySubtitle'),
        ),
        const SizedBox(height: 12),
        ...store.logs.map(
          (log) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: const EdgeInsets.all(13),
              radius: 16,
              child: Row(
                children: [
                  AppAvatar(name: log.actor, size: 36, colorIndex: log.tone),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: log.actor,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textSoft,
                                ),
                              ),
                              TextSpan(
                                text: ' ${log.action(store.language)}',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          style: const TextStyle(fontSize: 11),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          log.target,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.primaryBright,
                                fontSize: 9.5,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    l10n.relativeDate(log.date),
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: AppColors.textFaint, fontSize: 8.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
