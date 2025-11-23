import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'widgets/onboarding_painters.dart';
import 'widgets/onboarding_avatar_card.dart';
import 'widgets/onboarding_page_content.dart';
import 'widgets/onboarding_progress_button.dart';
import '../../core/constants/splash_data.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const SplashScreen({super.key, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final int _totalPages = 3;

  // Animation controllers
  late AnimationController _rippleController;
  late AnimationController _buttonScaleController;
  late AnimationController _pageContentController;
  late AnimationController _avatarController;

  // Animations
  late Animation<double> _rippleAnimation;
  late Animation<double> _buttonScaleAnimation;
  late Animation<double> _contentFadeAnimation;
  late Animation<double> _contentScaleAnimation;
  late Animation<Offset> _contentSlideAnimation;

  // Avatar stagger animations (5 avatars)
  late List<Animation<double>> _avatarFadeAnimations;
  late List<Animation<double>> _avatarScaleAnimations;

  bool _showRipple = false;

  @override
  void initState() {
    super.initState();

    // Initialize ripple animation controller
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _rippleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rippleController, curve: Curves.easeOut),
    );

    // Initialize button scale animation controller
    _buttonScaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _buttonScaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _buttonScaleController, curve: Curves.easeInOut),
    );

    // Initialize page content animation controller
    _pageContentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _contentFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _pageContentController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );
    _contentScaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _pageContentController,
        curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
      ),
    );
    _contentSlideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _pageContentController,
            curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    // Initialize avatar stagger animation controller
    _avatarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Create stagger animations for 5 avatars
    _avatarFadeAnimations = List.generate(5, (index) {
      final startInterval = index * 0.15; // 150ms delay between each
      final endInterval = startInterval + 0.4; // 400ms fade duration
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _avatarController,
          curve: Interval(
            startInterval.clamp(0.0, 1.0),
            endInterval.clamp(0.0, 1.0),
            curve: Curves.easeInOut,
          ),
        ),
      );
    });

    _avatarScaleAnimations = List.generate(5, (index) {
      final startInterval = index * 0.15;
      final endInterval = startInterval + 0.4;
      return Tween<double>(begin: 0.7, end: 1.0).animate(
        CurvedAnimation(
          parent: _avatarController,
          curve: Interval(
            startInterval.clamp(0.0, 1.0),
            endInterval.clamp(0.0, 1.0),
            curve: Curves.easeOutBack,
          ),
        ),
      );
    });

    // Start initial animations
    _pageContentController.forward();
    _avatarController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _rippleController.dispose();
    _buttonScaleController.dispose();
    _pageContentController.dispose();
    _avatarController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenSplash', true);
    widget.onFinished();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });

    // Reset and restart animations for new page
    _pageContentController.reset();
    _pageContentController.forward();

    _avatarController.reset();
    _avatarController.forward();
  }

  Future<void> _handleButtonPress() async {
    // Button press animation
    await _buttonScaleController.forward();
    _buttonScaleController.reverse();

    // Show ripple effect
    setState(() {
      _showRipple = true;
    });
    _rippleController.forward(from: 0.0);

    // Wait a bit for ripple to expand
    await Future.delayed(const Duration(milliseconds: 200));

    if (_currentPage == _totalPages - 1) {
      // Last page - finish onboarding
      _finishOnboarding();
    } else {
      // Go to next page with custom animation
      _pageController.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    }

    // Hide ripple after animation
    await Future.delayed(const Duration(milliseconds: 400));
    setState(() {
      _showRipple = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Main content
          Column(
            children: [
              const SizedBox(height: 40),
              // Top avatars row with connecting curve - rotated cards
              SizedBox(
                height: 180,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Dotted curve line
                    Positioned.fill(
                      child: CustomPaint(painter: DottedCurvePainter()),
                    ),
                    // Avatar cards with stagger animation
                    AnimatedBuilder(
                      animation: _avatarController,
                      builder: (context, child) {
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            SplashAvatarCard(
                              index: 0,
                              left: 11,
                              top: 70,
                              imageUrl:
                                  'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=200',
                              rotationAngle: -15,
                              borderColor: const Color(0xFFFFEB3B),
                              fadeAnimation: _avatarFadeAnimations[0],
                              scaleAnimation: _avatarScaleAnimations[0],
                            ),
                            SplashAvatarCard(
                              index: 1,
                              left: size.width * 0.22,
                              top: 55,
                              imageUrl:
                                  'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=200',
                              rotationAngle: 8,
                              borderColor: const Color(0xFF00BFA5),
                              fadeAnimation: _avatarFadeAnimations[1],
                              scaleAnimation: _avatarScaleAnimations[1],
                            ),
                            SplashAvatarCard(
                              index: 2,
                              left: size.width * 0.5 - 40,
                              top: 45,
                              imageUrl:
                                  'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200',
                              rotationAngle: 0,
                              borderColor: Colors.grey.shade300,
                              fadeAnimation: _avatarFadeAnimations[2],
                              scaleAnimation: _avatarScaleAnimations[2],
                            ),
                            SplashAvatarCard(
                              index: 3,
                              right: size.width * 0.22,
                              top: 55,
                              imageUrl:
                                  'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200',
                              rotationAngle: -8,
                              borderColor: const Color(0xFF8BC34A),
                              fadeAnimation: _avatarFadeAnimations[3],
                              scaleAnimation: _avatarScaleAnimations[3],
                            ),
                            SplashAvatarCard(
                              index: 4,
                              right: 10,
                              top: 70,
                              imageUrl:
                                  'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
                              rotationAngle: 15,
                              borderColor: const Color(0xFF2196F3),
                              fadeAnimation: _avatarFadeAnimations[4],
                              scaleAnimation: _avatarScaleAnimations[4],
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // PageView for splash content
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  itemCount: _totalPages,
                  itemBuilder: (context, index) {
                    return AnimatedBuilder(
                      animation: _pageContentController,
                      builder: (context, child) {
                        return SplashPageContent(
                          size: size,
                          imageUrl: SplashData.splashPages[index]['image']!,
                          title: SplashData.splashPages[index]['title']!,
                          description:
                              SplashData.splashPages[index]['description']!,
                          fadeAnimation: _contentFadeAnimation,
                          scaleAnimation: _contentScaleAnimation,
                          slideAnimation: _contentSlideAnimation,
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Page indicator with smooth_page_indicator
              SmoothPageIndicator(
                controller: _pageController,
                count: _totalPages,
                effect: const ExpandingDotsEffect(
                  dotColor: Color(0xFFE0E0E0),
                  activeDotColor: Color(0xFF00BFA5),
                  dotHeight: 8,
                  dotWidth: 8,
                  spacing: 16,
                ),
              ),

              const SizedBox(height: 30),

              // Start button with progress circle
              AnimatedBuilder(
                animation: _buttonScaleController,
                builder: (context, child) {
                  return AnimatedBuilder(
                    animation: _rippleController,
                    builder: (context, child) {
                      return SplashProgressButton(
                        currentPage: _currentPage,
                        totalPages: _totalPages,
                        onPressed: _handleButtonPress,
                        scaleAnimation: _buttonScaleAnimation,
                        rippleAnimation: _rippleAnimation,
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 40),
            ],
          ),

          // Ripple effect overlay
          if (_showRipple)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _rippleAnimation,
                builder: (context, child) {
                  return CustomPaint(
                    painter: RipplePainter(
                      animationValue: _rippleAnimation.value,
                      color: const Color(0xFF00BFA5),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
