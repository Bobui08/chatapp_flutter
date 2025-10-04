import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'dart:math' as math;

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

  // Splash page data
  final List<Map<String, String>> _splashPages = [
    {
      'image':
          'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400',
      'title': 'Now Discuss Anything',
      'description':
          'Create conferences, invite people. Discuss\nany topic together.',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1573497019940-1c28c88b4f3e?w=400',
      'title': 'Connect & Communicate',
      'description':
          'Chat with friends and family instantly.\nShare moments that matter.',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=400',
      'title': 'Stay Together Always',
      'description':
          'Voice calls, video chats, and more.\nNever miss a moment.',
    },
  ];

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
                    _buildAnimatedAvatar(
                      0,
                      left: 11,
                      top: 70,
                      imageUrl:
                          'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=200',
                      rotationAngle: -15,
                      borderColor: const Color(0xFFFFEB3B),
                    ),
                    _buildAnimatedAvatar(
                      1,
                      left: size.width * 0.22,
                      top: 55,
                      imageUrl:
                          'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=200',
                      rotationAngle: 8,
                      borderColor: const Color(0xFF00BFA5),
                    ),
                    _buildAnimatedAvatar(
                      2,
                      left: size.width * 0.5 - 40,
                      top: 45,
                      imageUrl:
                          'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200',
                      rotationAngle: 0,
                      borderColor: Colors.grey.shade300,
                    ),
                    _buildAnimatedAvatar(
                      3,
                      right: size.width * 0.22,
                      top: 55,
                      imageUrl:
                          'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200',
                      rotationAngle: -8,
                      borderColor: const Color(0xFF8BC34A),
                    ),
                    _buildAnimatedAvatar(
                      4,
                      right: 10,
                      top: 70,
                      imageUrl:
                          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
                      rotationAngle: 15,
                      borderColor: const Color(0xFF2196F3),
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
                    return _buildSplashPage(
                      size,
                      _splashPages[index]['image']!,
                      _splashPages[index]['title']!,
                      _splashPages[index]['description']!,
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
              _buildProgressButton(),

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

  // Build animated avatar with stagger effect
  Widget _buildAnimatedAvatar(
    int index, {
    double? left,
    double? right,
    required double top,
    required String imageUrl,
    required double rotationAngle,
    required Color borderColor,
  }) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      child: AnimatedBuilder(
        animation: _avatarController,
        builder: (context, child) {
          return FadeTransition(
            opacity: _avatarFadeAnimations[index],
            child: ScaleTransition(
              scale: _avatarScaleAnimations[index],
              child: _buildRotatedAvatarCard(
                imageUrl,
                rotationAngle,
                borderColor,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRotatedAvatarCard(
    String imageUrl,
    double rotationAngle,
    Color borderColor,
  ) {
    return Transform.rotate(
      angle: rotationAngle * math.pi / 180,
      child: Container(
        width: 70,
        height: 85,
        decoration: BoxDecoration(
          color: borderColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(3),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey.shade300,
                child: const Icon(Icons.person, size: 40, color: Colors.grey),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSplashPage(
    Size size,
    String imageUrl,
    String title,
    String description,
  ) {
    return AnimatedBuilder(
      animation: _pageContentController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _contentFadeAnimation,
          child: SlideTransition(
            position: _contentSlideAnimation,
            child: Column(
              children: [
                // Main center image with curved connector
                ScaleTransition(
                  scale: _contentScaleAnimation,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Curved line from center top
                      Positioned(
                        top: -50,
                        left: size.width / 2 - 50,
                        child: CustomPaint(
                          size: const Size(100, 100),
                          painter: TopCurveConnector(),
                        ),
                      ),
                      // Main image container
                      Center(
                        child: Container(
                          width: 260,
                          height: 320,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(140),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(140),
                            child: Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey.shade300,
                                  child: const Icon(
                                    Icons.person,
                                    size: 100,
                                    color: Colors.grey,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 60),

                // Title
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 8),

                // Decorative divider
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 60,
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.grey.shade300,
                            const Color(0xFF00BFA5),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF00BFA5),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 60,
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF00BFA5),
                            Colors.grey.shade300,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Description
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressButton() {
    final progress = (_currentPage + 1) / _totalPages;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: progress),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return AnimatedBuilder(
          animation: _buttonScaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _buttonScaleAnimation.value,
              child: SizedBox(
                width: 80,
                height: 80,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Progress circle
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(
                        value: value,
                        strokeWidth: 4,
                        backgroundColor: const Color(0xFFE0E0E0),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF008C7A),
                        ),
                      ),
                    ),
                    // Button with rotation animation
                    AnimatedBuilder(
                      animation: _rippleController,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _rippleAnimation.value * 0.1,
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: const Color(0xFF00BFA5),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF00BFA5,
                                  ).withValues(alpha: 0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: _handleButtonPress,
                                borderRadius: BorderRadius.circular(30),
                                child: const Icon(
                                  Icons.double_arrow_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// Custom painter for dotted curved line connecting avatars
class DottedCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final curvePaint = Paint()
      ..color = const Color(0xFF00BFA5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final verticalLinePaint = Paint()
      ..color = const Color(0xFF00BFA5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = const Color(0xFF00BFA5)
      ..style = PaintingStyle.fill;

    // Calculate avatar positions
    final avatarPositions = [
      {'x': 55.0, 'y': 105.0},
      {'x': size.width * 0.3, 'y': 90.0},
      {'x': size.width * 0.5, 'y': 80.0},
      {'x': size.width * 0.7, 'y': 90.0},
      {'x': size.width - 55, 'y': 105.0},
    ];

    // Draw the main curved line ABOVE avatars
    final curvePath = Path();

    // Define the curve points that match the wave shape
    final startX = 20.0;
    final endX = size.width - 20;

    // Start from left side
    curvePath.moveTo(startX, 30.0);

    // Create smooth wave curve across the top
    curvePath.cubicTo(
      size.width * 0.15,
      35.0,
      size.width * 0.22,
      20.0,
      size.width * 0.3,
      15.0,
    );

    curvePath.cubicTo(
      size.width * 0.38,
      10.0,
      size.width * 0.42,
      10.0,
      size.width * 0.5,
      10.0,
    );

    curvePath.cubicTo(
      size.width * 0.58,
      10.0,
      size.width * 0.62,
      10.0,
      size.width * 0.7,
      15.0,
    );

    curvePath.cubicTo(
      size.width * 0.78,
      20.0,
      size.width * 0.85,
      35.0,
      endX,
      30.0,
    );

    // Draw the dotted curve
    _drawDottedPath(canvas, curvePath, curvePaint);

    // Calculate exact points on the curve for each avatar
    final curvePoints = [
      {'curveX': 55.0, 'curveY': 30.0},
      {'curveX': size.width * 0.3, 'curveY': 15.0},
      {'curveX': size.width * 0.5, 'curveY': 10.0},
      {'curveX': size.width * 0.7, 'curveY': 15.0},
      {'curveX': size.width - 55, 'curveY': 30.0},
    ];

    // Draw vertical dashed lines connecting curve to avatars
    for (int i = 0; i < avatarPositions.length; i++) {
      final avatarX = avatarPositions[i]['x']!;
      final avatarY = avatarPositions[i]['y']!;
      final curveX = curvePoints[i]['curveX']!;
      final curveYPos = curvePoints[i]['curveY']!;

      _drawDottedVerticalLine(
        canvas,
        Offset(curveX, curveYPos),
        Offset(avatarX, avatarY - 10), // Stop just above avatar
        verticalLinePaint,
      );

      // Draw dot on the curve
      canvas.drawCircle(Offset(curveX, curveYPos), 4, dotPaint);
    }
  }

  void _drawDottedPath(Canvas canvas, Path path, Paint paint) {
    final metric = path.computeMetrics().first;
    const dashLength = 5.0;
    const gapLength = 5.0;
    double distance = 0.0;

    while (distance < metric.length) {
      final start = metric.getTangentForOffset(distance)!.position;
      distance += dashLength;
      if (distance > metric.length) {
        final end = metric.getTangentForOffset(metric.length)!.position;
        canvas.drawLine(start, end, paint);
        break;
      }
      final end = metric.getTangentForOffset(distance)!.position;
      canvas.drawLine(start, end, paint);
      distance += gapLength;
    }
  }

  void _drawDottedVerticalLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint,
  ) {
    const dashHeight = 5.0;
    const gapHeight = 5.0;

    double currentY = start.dy;

    while (currentY < end.dy) {
      final lineStart = Offset(start.dx, currentY);
      final lineEnd = Offset(
        start.dx,
        (currentY + dashHeight).clamp(start.dy, end.dy),
      );
      canvas.drawLine(lineStart, lineEnd, paint);
      currentY += dashHeight + gapHeight;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for top curve connector to main image
class TopCurveConnector extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw dotted vertical line
    const dashHeight = 5.0;
    const dashSpace = 5.0;
    double startY = 0;

    while (startY < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for ripple effect
class RipplePainter extends CustomPainter {
  final double animationValue;
  final Color color;

  RipplePainter({required this.animationValue, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (animationValue == 0.0) return;

    // Calculate ripple center (bottom center where button is)
    final center = Offset(size.width / 2, size.height - 100);

    // Maximum radius to cover entire screen
    final maxRadius = math.sqrt(
      math.pow(size.width, 2) + math.pow(size.height, 2),
    );

    // Current radius based on animation value
    final radius = maxRadius * animationValue;

    // Create gradient paint for ripple
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: 0.3 * (1 - animationValue)),
          color.withValues(alpha: 0.1 * (1 - animationValue)),
          color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    // Draw the ripple circle
    canvas.drawCircle(center, radius, paint);

    // Draw outer ring
    final ringPaint = Paint()
      ..color = color.withValues(alpha: 0.4 * (1 - animationValue))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    canvas.drawCircle(center, radius * 0.8, ringPaint);
  }

  @override
  bool shouldRepaint(RipplePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
