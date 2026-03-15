import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/constants/responsive.dart';

class DashboardHeroCard extends StatelessWidget {
  const DashboardHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    // Access dynamic colors from ThemeController
    final colors = context.watch<ThemeController>().colors;
    final palette = context.watch<ThemeController>().palette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobileLayout = constraints.maxWidth < Responsive.mobileMax;

        return Container(
          width: double.infinity,
          padding: Responsive.paddingAll(context),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: palette.heroGradient,
          ),
          child: isMobileLayout
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ready to learn something\namazing today?',
                      style: TextStyle(
                        fontSize: Responsive.h1(context),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: Responsive.padding(context)),
                    Text(
                      'Organize your study materials, revise smarter,\nand track your progress.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: Responsive.body(context),
                      ),
                    ),
                    SizedBox(
                      height: Responsive.padding(
                        context,
                        mobile: 12,
                        tablet: 16,
                        desktop: 20,
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: colors.primary,
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.padding(
                            context,
                            mobile: 16,
                            desktop: 24,
                          ),
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {},
                      child: Text(
                        'Start Studying',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: Responsive.bodyLarge(context),
                        ),
                      ),
                    ),
                    SizedBox(height: Responsive.padding(context)),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Icon(
                        Icons.auto_graph,
                        size: Responsive.getIconSize(context, base: 90),
                        color: Colors.white24,
                      ),
                    ),
                  ],
                )
              : Row(
            children: [
              // TEXT SECTION
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ready to learn something\namazing today?',
                      style: TextStyle(
                        fontSize: Responsive.h1(context),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Organize your study materials, revise smarter,\nand track your progress.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: Responsive.body(context),
                      ),
                    ),
                    SizedBox(height: Responsive.padding(context, mobile: 12, tablet: 16, desktop: 20)),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: colors.primary,
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.padding(context, mobile: 16, desktop: 24),
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        // You could trigger onQuickNavigate here if needed
                      },
                      child: Text(
                        'Start Studying',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: Responsive.bodyLarge(context),
                        ),
                      ),
                    )
                  ],
                ),
              ),

              SizedBox(width: Responsive.padding(context, mobile: 12, tablet: 16, desktop: 20)),

              // DECORATIVE ICON
              Icon(
                Icons.auto_graph,
                size: Responsive.getIconSize(context, base: 90),
                color: Colors.white24,
              ),
            ],
          ),
        );
      },
    );
  }
}
