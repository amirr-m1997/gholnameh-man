import 'package:flutter/material.dart';

import 'data/legal_data.dart';
import 'theme/app_theme.dart';
import 'widgets/app_widgets.dart';

class EducationPage extends StatelessWidget {
  final List<ChecklistItem> goldenItems;
  final VoidCallback onChanged;

  const EducationPage({
    super.key,
    required this.goldenItems,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final doneCount = goldenItems.where((e) => e.checked).length;
    final colorScheme = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('آموزش اصالت و سلامت'),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(58),
            child: PillTabBarContainer(
              tabBar: TabBar(
                tabs: [
                  Tab(text: 'مراحل بررسی'),
                  Tab(text: 'مدارک و جدول‌ها'),
                  Tab(text: 'چک‌لیست طلایی'),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            // تب ۱: ۶ موضوع اصلی بررسی اصالت و سلامت
            ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                110,
              ),
              children: [
                const InfoBanner(
                  icon: Icons.verified_user_outlined,
                  text:
                      'هیچ‌وقت فقط به حرف فروشنده یا عکس مدارک اعتماد نکنید. استعلام‌های رسمی، کارشناسی مستقل و انتقال قانونی را قبل از تسویه نهایی جدی بگیرید.',
                ),
                const SizedBox(height: AppSpacing.md),
                ...educationSections.map(
                  (section) => Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Theme(
                      data: Theme.of(context)
                          .copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.xs,
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          0,
                          AppSpacing.lg,
                          AppSpacing.lg,
                        ),
                        title: Text(
                          section.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer
                                    .withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                section.badge,
                                style: TextStyle(
                                  color: colorScheme.onPrimaryContainer,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        children: [
                          for (final p in section.points)
                            Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.check_circle_outline,
                                    size: 16,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      p,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        height: 1.55,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (section.warning != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            InfoBanner(
                              icon: Icons.warning_amber_rounded,
                              text: section.warning!,
                              isWarning: true,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // تب ۲: کارت‌های واکنش‌گرا به‌جای جدول‌های مستعد بیرون‌زدگی
            ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                110,
              ),
              children: [
                Text(
                  'قسمت‌های مهم برای بررسی تصادف سنگین',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: AppSpacing.sm),
                ...crashInspectionTable.map(
                  (r) => KeyValueItemCard(label: r.col1, value: r.col2),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'مدارک و استعلام‌های ضروری قبل از معامله',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: AppSpacing.sm),
                ...requiredDocsTable.map(
                  (r) => KeyValueItemCard(label: r.col1, value: r.col2),
                ),
              ],
            ),
            // تب ۳: چک‌لیست طلایی قبل از خرید با نوار پیشرفت
            Column(
              children: [
                ProgressSummaryCard(
                  title: 'چک‌لیست طلایی قبل از خرید',
                  done: doneCount,
                  total: goldenItems.length,
                  trailing: TextButton.icon(
                    onPressed: doneCount == 0
                        ? null
                        : () {
                            for (final item in goldenItems) {
                              item.checked = false;
                            }
                            onChanged();
                          },
                    icon: const Icon(Icons.clear_all, size: 18),
                    label: const Text('پاک کردن'),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xs,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    itemCount: goldenItems.length,
                    itemBuilder: (context, index) {
                      final item = goldenItems[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: CheckboxListTile(
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppRadius.card,
                          ),
                          value: item.checked,
                          onChanged: (v) {
                            item.checked = v ?? false;
                            onChanged();
                          },
                          title: Text(
                            item.text,
                            style: TextStyle(
                              fontSize: 14,
                              decoration: item.checked
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: item.checked
                                  ? colorScheme.onSurfaceVariant
                                  : colorScheme.onSurface,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
