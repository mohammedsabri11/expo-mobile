import 'package:flutter/material.dart';
import '../../core/config/app_theme.dart';

class EmptyStateWidget extends StatelessWidget {
  final String message;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onAction;
  final String? actionText;

  const EmptyStateWidget({
    super.key,
    required this.message,
    this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.onAction,
    this.actionText,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: AppColors.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (onAction != null && actionText != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionText!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class NoEventsWidget extends StatelessWidget {
  final VoidCallback? onRefresh;

  const NoEventsWidget({
    super.key,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      message: 'لا توجد فعاليات',
      subtitle: 'لم يتم العثور على فعاليات حالياً',
      icon: Icons.event_busy,
      onAction: onRefresh,
      actionText: onRefresh != null ? 'تحديث' : null,
    );
  }
}

class NoListingsWidget extends StatelessWidget {
  final VoidCallback? onAction;

  const NoListingsWidget({
    super.key,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      message: 'لا توجد مواقع',
      subtitle: 'لم يتم العثور على مواقع متاحة',
      icon: Icons.storefront_outlined,
      onAction: onAction,
      actionText: onAction != null ? 'تغيير الفلاتر' : null,
    );
  }
}

class NoBookingsWidget extends StatelessWidget {
  final VoidCallback? onAction;

  const NoBookingsWidget({
    super.key,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      message: 'لا توجد حجوزات',
      subtitle: 'لم تقم بأي حجوزات بعد',
      icon: Icons.bookmark_outline,
      onAction: onAction,
      actionText: onAction != null ? 'استعرض الفعاليات' : null,
    );
  }
}

class NoZonesWidget extends StatelessWidget {
  const NoZonesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyStateWidget(
      message: 'لا توجد مناطق',
      subtitle: 'لم يتم إضافة مناطق لهذه الفعالية بعد',
      icon: Icons.location_off,
    );
  }
}

class NoSearchResultsWidget extends StatelessWidget {
  final VoidCallback? onClearSearch;

  const NoSearchResultsWidget({
    super.key,
    this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      message: 'لا توجد نتائج',
      subtitle: 'جرب البحث بكلمات مختلفة',
      icon: Icons.search_off,
      onAction: onClearSearch,
      actionText: onClearSearch != null ? 'مسح البحث' : null,
    );
  }
}
