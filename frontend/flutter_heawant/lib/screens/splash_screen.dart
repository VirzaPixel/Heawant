import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'wrapper_screen.dart'; // ✅ UBAH: Import WrapperScreen, bukan HomeScreen

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textSlide;
  late Animation<Color?> _backgroundColor;
  List<Widget> _floatingIcons = [];
  bool _showLoading = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.3, 0.8, curve: Curves.easeInOut),
      ),
    );

    _textSlide = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.5, 1.0, curve: Curves.easeOutBack),
      ),
    );

    _backgroundColor = ColorTween(
      begin: Color(0xFF00695C),
      end: Color(0xFF004D40),
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    // Create floating icons
    _createFloatingIcons();

    // Start animation
    _controller.forward();

    // Show loading after logo animation
    Timer(Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() {
          _showLoading = true;
        });
      }
    });

    _initializeApp();
  }

  void _createFloatingIcons() {
    final icons = [
      Icons.pets,
      Icons.agriculture,
      Icons.favorite,
      Icons.attach_money,
      Icons.star,
      Icons.verified,
    ];

    _floatingIcons = List.generate(icons.length, (index) {
      return Positioned(
        left: _randomPosition(0.2, 0.8),
        top: _randomPosition(0.1, 0.9),
        child: _FloatingIcon(
          icon: icons[index],
          index: index,
        ),
      );
    });
  }

  double _randomPosition(double min, double max) {
    return min + (max - min) * (0.2 + 0.6 * (DateTime.now().millisecondsSinceEpoch % 1000) / 1000);
  }

  Future<void> _initializeApp() async {
    print('🔄 [SPLASH] Starting initialization...');
    
    // Wait for animations to complete
    await Future.delayed(Duration(milliseconds: 2200));

    // Check authentication
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.checkAuth();

    print('🔍 [SPLASH] After checkAuth:');
    print('   - isAuthenticated: ${authProvider.isAuthenticated}');
    print('   - isAdmin: ${authProvider.isAdmin}');
    print('   - User email: ${authProvider.user?.email}');
    print('   - User role: ${authProvider.user?.role}');

    // ✅ UBAH: Navigate ke WrapperScreen, bukan HomeScreen
    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => WrapperScreen(), // ✅ INI YANG DIPERBAIKI!
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          transitionDuration: Duration(milliseconds: 800),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: _backgroundColor.value,
          body: Stack(
            children: [
              // Background gradient
              Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topLeft,
                    radius: 1.5,
                    colors: [
                      _backgroundColor.value!.withOpacity(0.9),
                      _backgroundColor.value!.withOpacity(0.7),
                      _backgroundColor.value!.withOpacity(0.5),
                    ],
                    stops: [0.0, 0.5, 1.0],
                  ),
                ),
              ),

              // Animated pattern
              _buildAnimatedPattern(),

              // Floating icons
              ..._floatingIcons,

              // Main content
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Animated logo container
                    Transform.scale(
                      scale: _logoScale.value,
                      child: Opacity(
                        opacity: _logoOpacity.value,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 20,
                                spreadRadius: 5,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Center(
                            child: ShaderMask(
                              shaderCallback: (bounds) {
                                return LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF00695C),
                                    Color(0xFF004D40),
                                    Color(0xFF00251A),
                                  ],
                                ).createShader(bounds);
                              },
                              child: Icon(
                                Icons.pets,
                                size: 60,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 30),

                    // App name with animation
                    Transform.translate(
                      offset: Offset(0, _textSlide.value),
                      child: Opacity(
                        opacity: _logoOpacity.value,
                        child: Column(
                          children: [
                            ShaderMask(
                              shaderCallback: (bounds) {
                                return LinearGradient(
                                  colors: [
                                    Colors.white,
                                    Colors.white.withOpacity(0.9),
                                    Colors.white.withOpacity(0.7),
                                  ],
                                  stops: [0.0, 0.5, 1.0],
                                ).createShader(bounds);
                              },
                              child: Text(
                                'HeaWant',
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'Poppins',
                                  letterSpacing: 2.0,
                                  height: 1.1,
                                ),
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Jual Beli Hewan Kurban',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white.withOpacity(0.9),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w300,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 60),

                    // Loading section
                    if (_showLoading)
                      AnimatedOpacity(
                        opacity: _showLoading ? 1.0 : 0.0,
                        duration: Duration(milliseconds: 500),
                        child: Column(
                          children: [
                            SizedBox(
                              width: 150,
                              child: LinearProgressIndicator(
                                backgroundColor: Colors.white.withOpacity(0.2),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                                borderRadius: BorderRadius.circular(10),
                                minHeight: 4,
                              ),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Menyiapkan pengalaman terbaik...',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.8),
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              // Bottom info
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: AnimatedOpacity(
                  opacity: _showLoading ? 1.0 : 0.0,
                  duration: Duration(milliseconds: 500),
                  child: Column(
                    children: [
                      Text(
                        '© 2024 HeaWant App',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.6),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Versi 1.0.0',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withOpacity(0.5),
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnimatedPattern() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _AnimatedPatternPainter(
            animationValue: _controller.value,
          ),
          size: MediaQuery.of(context).size,
        );
      },
    );
  }
}

class _FloatingIcon extends StatefulWidget {
  final IconData icon;
  final int index;

  const _FloatingIcon({required this.icon, required this.index});

  @override
  __FloatingIconState createState() => __FloatingIconState();
}

class __FloatingIconState extends State<_FloatingIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: Duration(milliseconds: 2000 + widget.index * 300),
      vsync: this,
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: 0, end: 20).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _opacityAnimation = Tween<double>(begin: 0.1, end: 0.3).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value),
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Icon(
              widget.icon,
              size: 24 + widget.index * 2,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }
}

class _AnimatedPatternPainter extends CustomPainter {
  final double animationValue;

  _AnimatedPatternPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05 + animationValue * 0.05)
      ..style = PaintingStyle.fill;

    final spacing = 60.0;
    final offset = animationValue * 20;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        final dx = x + offset * (y / size.height);
        final dy = y + offset * (x / size.width);
        
        canvas.drawCircle(
          Offset(dx, dy),
          2.0 + animationValue * 2,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}