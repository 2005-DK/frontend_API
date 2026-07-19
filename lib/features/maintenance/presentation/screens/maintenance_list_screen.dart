import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../../auth/domain/user_model.dart';
import '../../domain/maintenance_model.dart';
import '../../domain/maintenance_provider.dart';

class MaintenanceListScreen extends ConsumerWidget {
  const MaintenanceListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(myMaintenanceRequestsProvider);
    final isOwner =
        ref.watch(authControllerProvider).user?.role == UserRole.owner;

    return AppScaffold(
      currentRoute: '/maintenance',
      appBar: AppBar(title: const Text('Maintenance')),
      floatingActionButton: !isOwner
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/maintenance/create'),
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.primary,
              icon: const Icon(Icons.add),
              label: const Text('Signaler'),
            )
          : null,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(myMaintenanceRequestsProvider.notifier).refresh(),
          child: requestsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      error.toString(),
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                ),
              ],
            ),
            data: (requests) => requests.isEmpty
                ? ListView(
                    children: const [_EmptyState()],
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: requests
                        .map(
                          (request) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _MaintenanceCard(
                              request: request,
                              isOwner: isOwner,
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ),
      ),
    );
  }
}

class _MaintenanceCard extends StatelessWidget {
  const _MaintenanceCard({required this.request, required this.isOwner});

  final MaintenanceRequestModel request;
  final bool isOwner;

  StatusTone _statusTone(MaintenanceStatus status) => switch (status) {
    MaintenanceStatus.newRequest => StatusTone.warning,
    MaintenanceStatus.inProgress => StatusTone.neutral,
    MaintenanceStatus.resolved => StatusTone.success,
    MaintenanceStatus.rejected => StatusTone.error,
  };

  StatusTone _priorityTone(MaintenancePriority priority) => switch (priority) {
    MaintenancePriority.low => StatusTone.neutral,
    MaintenancePriority.medium => StatusTone.warning,
    MaintenancePriority.high => StatusTone.error,
    MaintenancePriority.urgent => StatusTone.error,
  };

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return AppCard(
      onTap: () => context.push('/maintenance/${request.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              StatusBadge(
                label: request.status.label,
                tone: _statusTone(request.status),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            request.property.title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          if (isOwner)
            Text(
              'Locataire : ${request.tenant.name}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              StatusBadge(
                label: request.priority.label,
                tone: _priorityTone(request.priority),
              ),
              const Spacer(),
              Text(
                dateFormat.format(request.createdAt),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.build_outlined,
              size: 56,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: 16),
            Text(
              "Aucune demande de maintenance pour l'instant.",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
