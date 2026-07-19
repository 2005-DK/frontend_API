import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../../auth/domain/user_model.dart';

/// Accueil provisoire par rôle. Sera remplacé par le vrai tableau de
/// bord (Phase 11) ; pour l'instant valide juste que la session
/// propriétaire/locataire fonctionne de bout en bout.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final roleLabel = user?.role == UserRole.owner
        ? 'Propriétaire'
        : 'Locataire';

    return Scaffold(
      appBar: AppBar(
        title: Text('Accueil — $roleLabel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Mon profil',
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                onTap: () => context.push('/profile'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? '',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    Text(
                      user?.phone ?? '',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user?.isEmailVerified == true
                          ? 'Email vérifié'
                          : 'Email non vérifié',
                      style: TextStyle(
                        color: user?.isEmailVerified == true
                            ? AppColors.success
                            : AppColors.warning,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (user?.role == UserRole.owner) ...[
                AppButton(
                  label: 'Mes biens',
                  onPressed: () => context.push('/properties'),
                ),
                const SizedBox(height: 12),
              ],
              AppButton(
                label: 'Mes baux',
                variant: AppButtonVariant.outline,
                onPressed: () => context.push('/leases'),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Mes paiements',
                variant: AppButtonVariant.outline,
                onPressed: () => context.push('/payments'),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Mes quittances',
                variant: AppButtonVariant.outline,
                onPressed: () => context.push('/receipts'),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Maintenance',
                variant: AppButtonVariant.outline,
                onPressed: () => context.push('/maintenance'),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Messages',
                variant: AppButtonVariant.outline,
                onPressed: () => context.push('/messages'),
              ),
              const SizedBox(height: 24),
              const Text(
                'Les modules Notifications, Tableau de bord... arrivent aux phases suivantes.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const Spacer(),
              AppButton(
                label: 'Se déconnecter',
                variant: AppButtonVariant.outline,
                onPressed: () =>
                    ref.read(authControllerProvider.notifier).logout(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
