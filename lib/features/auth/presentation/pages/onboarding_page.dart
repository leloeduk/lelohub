import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../core/constants/app_string.dart';
import '../../../../core/services/prefs_service.dart';
import '../widgets/customer_onboarding.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final controller = PageController();
  bool isLastPage = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        padding: EdgeInsets.only(bottom: 100),
        child: PageView(
          onPageChanged: (index) {
            setState(() {
              isLastPage = index == 2;
            });
          },

          controller: controller,
          children: [
            CustomerOnboarding(
              title: "grgr",
              description: "gtuyty",
              // give me a network image url the true one comme from unsplash
              imageUrl:
                  "https://images.unsplash.com/photo-1501854140801-5d02fa93a14b",
            ),

            CustomerOnboarding(
              title: "grgr",
              description: "gtuyty",
              // give me a network image url the true one comme from unsplash
              imageUrl:
                  "https://images.unsplash.com/photo-1501854140801-5d02fa93a14b",
            ),
            CustomerOnboarding(
              title: "grgr",
              description: "gtuyty",
              // give me a network image url the true one comme from unsplash
              imageUrl:
                  "https://images.unsplash.com/photo-1501854140801-5d02fa93a14b",
            ),
          ],
        ),
      ),
      bottomSheet: isLastPage
          ? GestureDetector(
              onTap: () async {
                await PrefsService.setOnboardingDone();
                if (context.mounted) {
                  context.go('/login');
                }
              },
              child: Container(
                height: 50,
                width: double.infinity,
                margin: EdgeInsets.only(bottom: 30, right: 20, left: 20),
                decoration: BoxDecoration(
                  color: Colors.deepPurple,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    "Commencer",
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                ),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () {
                      controller.jumpToPage(2);
                    },
                    child: Text(AppString.skip),
                  ),
                  SmoothPageIndicator(
                    controller: controller,
                    count: 3,
                    effect: WormEffect(
                      dotHeight: 20,
                      dotWidth: 20,
                      activeDotColor: Colors.deepPurple,
                    ),
                    onDotClicked: (index) {
                      controller.animateToPage(
                        index,
                        duration: Duration(milliseconds: 300),
                        curve: Curves.ease,
                      );
                    },
                  ),
                  TextButton(
                    onPressed: () {
                      controller.nextPage(
                        duration: Duration(milliseconds: 300),
                        curve: Curves.ease,
                      );
                    },
                    child: Text(AppString.next),
                  ),
                ],
              ),
            ),
    );
  }
}
