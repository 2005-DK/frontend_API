import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../../auth/domain/user_model.dart';
import '../../domain/payment_model.dart';
import '../../domain/payment_provider.dart';

class PaymentListScreen extends ConsumerWidget {
  const PaymentListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(myPaymentsProvider);
    final isOwner =
        ref.watch(authControllerProvider).user?.role == UserRole.owner;

    return AppScaffold(
      currentRoute: '/payments',
      appBar: AppBar(title: const Text('Mes paiements')),
      floatingActionButton: !isOwner
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/payments/initiate'),
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.primary,
              icon: const Icon(Icons.payments_outlined),
              label: const Text('Payer'),
            )
          : null,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(myPaymentsProvider.notifier).refresh();
            ref.invalidate(paymentStatsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const _StatsSummary(),
              const SizedBox(height: 16),
              paymentsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      error.toString(),
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                ),
                data: (payments) => payments.isEmpty
                    ? const _EmptyState()
                    : Column(
                        children: payments
                            .map(
                              (payment) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _PaymentCard(
                                  payment: payment,
                                  isOwner: isOwner,
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsSummary extends ConsumerWidget {
  const _StatsSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(paymentStatsProvider);
    final currency = NumberFormat.currency(
      locale: 'fr_FR',
      symbol: 'FCFA',
      decimalDigits: 0,
    );

    return statsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (error, _) => const SizedBox.shrink(),
      data: (stats) => Row(
        children: [
          Expanded(
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total validé',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currency.format(stats.totalValidated),
                    style: const TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'En attente',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currency.format(stats.totalPending),
                    style: const TextStyle(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentCard extends ConsumerStatefulWidget {
  const _PaymentCard({required this.payment, required this.isOwner});

  final Payment payment;
  final bool isOwner;

  @override
  ConsumerState<_PaymentCard> createState() => _PaymentCardState();
}

class _PaymentCardState extends ConsumerState<_PaymentCard> {
  bool _isValidating = false;

  Future<void> _validate() async {
    setState(() => _isValidating = true);
    try {
      await ref.read(paymentRepositoryProvider).update(widget.payment.id, {
        'status': 'validated',
      });
      await ref.read(myPaymentsProvider.notifier).refresh();
      ref.invalidate(paymentStatsProvider);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _isValidating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'fr_FR',
      symbol: 'FCFA',
      decimalDigits: 0,
    );
    final dateFormat = DateFormat('dd/MM/yyyy');
    final payment = widget.payment;

    return AppCard(
      onTap: () => context.push('/payments/${payment.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  payment.propertyTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              StatusBadge(
                label: payment.status.label,
                tone: _toneFor(payment.status),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Période : ${payment.periodCovered}',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          if (widget.isOwner)
            Text(
              'Locataire : ${payment.tenantName}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                dateFormat.format(payment.paymentDate),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Text(
                currency.format(payment.amount),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (widget.isOwner && payment.status == PaymentStatus.pending) ...[
            const SizedBox(height: 12),
            AppButton(
              label: 'Valider',
              isLoading: _isValidating,
              onPressed: _validate,
            ),
          ],
        ],
      ),
    );
  }

  StatusTone _toneFor(PaymentStatus status) => switch (status) {
    PaymentStatus.validated => StatusTone.success,
    PaymentStatus.pending => StatusTone.warning,
    PaymentStatus.late => StatusTone.error,
    PaymentStatus.partial => StatusTone.warning,
  };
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
              Icons.receipt_long_outlined,
              size: 56,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: 16),
            Text(
              "Aucun paiement pour l'instant.",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
