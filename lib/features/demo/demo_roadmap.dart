import 'package:flutter/material.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';

class RoadmapSection {
  final int number;
  final String title;
  final List<String> units;

  const RoadmapSection({required this.number, required this.title, required this.units});
}

class DemoRoadmap extends StatefulWidget {
  const DemoRoadmap({super.key});

  @override
  State<DemoRoadmap> createState() => _DemoRoadmapState();
}

class _DemoRoadmapState extends State<DemoRoadmap> {
  final TextEditingController _sectionController = TextEditingController();
  late final PageController _pageController;

  int _currentStep = 3;
  final int _totalSteps = 4;
  int _currentPage = 0;

  final List<RoadmapSection> _sections = const [
    RoadmapSection(
      number: 1,
      title: 'Function of stocks',
      units: [
        'What Section do you Find Interesting',
        'What Section do you Find Interesting',
        'What Section do you Find Interesting',
        'What Section do you Find Interesting',
      ],
    ),
    RoadmapSection(
      number: 2,
      title: 'Market Analysis',
      units: ['Understanding market trends', 'Technical analysis basics', 'Fundamental analysis'],
    ),
    RoadmapSection(
      number: 3,
      title: 'Trading Strategies',
      units: [
        'Day trading techniques',
        'Swing trading methods',
        'Risk management',
        'Portfolio diversification',
      ],
    ),
    RoadmapSection(
      number: 4,
      title: 'Investment Planning',
      units: ['Long-term investing', 'Retirement planning'],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _sectionController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _addSection() {
    if (_sectionController.text.trim().isEmpty) return;
    _sectionController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Static Header
            _RoadmapHeader(
              currentStep: _currentStep,
              totalSteps: _totalSteps,
              onBack: () => Navigator.of(context).maybePop(),
            ),

            // PageView for entire roadmap content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _sections.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final section = _sections[index];
                  return _RoadmapPage(section: section, totalSections: _sections.length);
                },
              ),
            ),

            // Page indicators
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_sections.length, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index ? Colors.grey.shade600 : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),

            // Static Input at bottom
            _SectionInput(controller: _sectionController, onSend: _addSection),
          ],
        ),
      ),
    );
  }
}

class _RoadmapPage extends StatelessWidget {
  const _RoadmapPage({required this.section, required this.totalSections});

  final RoadmapSection section;
  final int totalSections;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 24),
          Text(
            section.title,
            style: AppFonts.titleMedium(color: AppColors.text, fontWeight: semiBold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 60),
          _RoadmapPageItem(number: section.number, totalSections: totalSections),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _UnitsCard(units: section.units),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _RoadmapHeader extends StatelessWidget {
  const _RoadmapHeader({required this.currentStep, required this.totalSteps, required this.onBack});

  final int currentStep;
  final int totalSteps;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          const _BackButton(),
          const SizedBox(width: 16),
          const Spacer(),
          SizedBox(width: 100, child: _ProgressBar(progress: currentStep / totalSteps)),
          const Spacer(),
          const SizedBox(width: 16),
          Text('$currentStep/$totalSteps', style: AppFonts.bodySmall(color: AppColors.text01)),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).maybePop(),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F7),
          shape: BoxShape.circle,
          border: Border.all(color: black015),
        ),
        child: Icon(Icons.arrow_back_ios_new, size: 13, color: AppColors.text04),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade400,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}

class _RoadmapPageItem extends StatelessWidget {
  const _RoadmapPageItem({required this.number, required this.totalSections});

  final int number;
  final int totalSections;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Left line
        Container(
          width: 60,
          height: 4,
          decoration: BoxDecoration(
            color: number > 1 ? Colors.grey.shade300 : Colors.transparent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        // Number card
        Container(
          width: 80,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade400, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            '$number',
            style: AppFonts.titleLarge(color: AppColors.text, fontWeight: semiBold),
          ),
        ),
        // Right line
        Container(
          width: 60,
          height: 4,
          decoration: BoxDecoration(
            color: number < totalSections ? Colors.grey.shade300 : Colors.transparent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}

class _UnitsCard extends StatelessWidget {
  const _UnitsCard({required this.units});

  final List<String> units;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Units',
            style: AppFonts.bodyMedium(color: AppColors.text, fontWeight: semiBold),
          ),
          const SizedBox(height: 16),
          ...units.map(
            (unit) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('•  ', style: AppFonts.bodyMedium(color: AppColors.text03)),
                  Expanded(
                    child: Text(
                      unit,
                      style: AppFonts.bodyMedium(color: AppColors.text03, fontWeight: medium),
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

class _SectionInput extends StatelessWidget {
  const _SectionInput({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'Type to edit sections',
                  hintStyle: AppFonts.bodySmall(color: AppColors.text02),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.all(8),
                ),
                style: AppFonts.bodySmall(color: AppColors.text),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onSend,
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_upward, size: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
