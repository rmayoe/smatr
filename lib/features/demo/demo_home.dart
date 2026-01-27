import 'package:flutter/material.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

class DemoHome extends StatefulWidget {
  const DemoHome({super.key});

  @override
  State<DemoHome> createState() => _DemoHomeState();
}

class _DemoHomeState extends State<DemoHome> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(padding: const EdgeInsets.all(16.0), child: _StocksCard()),
      ),
    );
  }
}

class _StocksCard extends StatelessWidget {
  const _StocksCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stocks and willpower',
                      style: AppFonts.bodySmall(color: AppColors.text02),
                    ),
                    const SizedBox(height: 7),
                    Text('Investing can be interesting', style: AppFonts.bodyMedium()),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: black02),
                          ),
                          child: Text('5 mins', style: AppFonts.bodyXS()),
                        ),
                        const SizedBox(width: 8),
                        Text('@3:00pm', style: AppFonts.bodyXS()),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.shade300, width: 2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Discover how the you can make investing work to your good, through the laws of making power',
            style: AppFonts.bodySmall(color: AppColors.text01).copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }
}
