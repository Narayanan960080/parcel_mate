import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/services/version_check_service.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/auth/presentation/screens/profile_setup_screen.dart';
import 'package:parcel_mate/core/services/deep_link_service.dart';

class Particle {
  double x;
  double y;
  double size;
  double speed;
  double opacity;
  double maxOpacity;

  Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
    required this.maxOpacity,
  });
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double animationValue;

  ParticlePainter({required this.particles, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    for (var p in particles) {
      final paint = Paint()
        ..color = AppTheme.accentBlue.withValues(alpha: p.opacity)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(p.x, p.y), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) => true;
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _introController;
  late AnimationController _idleController;

  // Intro animations
  late Animation<double> _logoScale;
  late Animation<double> _logoRotation;
  late Animation<double> _logoOpacity;
  late Animation<double> _letterSpacing;
  late Animation<double> _titleOpacity;
  late Animation<double> _taglineOpacity;
  late Animation<double> _taglineSlide;


  // Animation and redirection state
  bool _animationFinished = false;

  // Particle properties
  final List<Particle> _particles = [];
  final int _particleCount = 30;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    // 1. Logo Scale and Opacity
    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );

    _logoRotation = Tween<double>(begin: -0.5, end: 0.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ),
    );

    // 2. Letter spacing animation for the title "Parcel Mate"
    _letterSpacing = Tween<double>(begin: 12.0, end: 1.5).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.3, 0.8, curve: Curves.easeOutCubic),
      ),
    );

    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.3, 0.7, curve: Curves.easeIn),
      ),
    );

    // 3. Tagline fade + slide up
    _taglineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.5, 0.85, curve: Curves.easeIn),
      ),
    );

    _taglineSlide = Tween<double>(begin: 20.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.5, 0.85, curve: Curves.easeOutCubic),
      ),
    );



    _introController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _animationFinished = true;
        });
        _checkRedirect();
      }
    });

    _introController.forward();
  }

  @override
  void dispose() {
    _introController.dispose();
    _idleController.dispose();
    super.dispose();
  }

  Future<void> _checkRedirect() async {
    if (!_animationFinished) return;
    if (!mounted) return;
    
    // Perform version and maintenance checks first
    final versionService = context.read<VersionCheckService>();
    await versionService.initialize();
    final status = await versionService.checkVersionStatus();
    
    if (!mounted) return;
    
    if (status == VersionStatus.maintenance) {
      Navigator.of(context).pushReplacementNamed('/maintenance');
      return;
    } else if (status == VersionStatus.forceUpdate) {
      Navigator.of(context).pushReplacementNamed(
        '/update',
        arguments: {
          'isForceUpdate': true,
          'latestVersion': versionService.latestVersion,
          'minimumVersion': versionService.minimumVersion,
        },
      );
      return;
    } else if (status == VersionStatus.flexibleUpdate) {
      Navigator.of(context).pushReplacementNamed(
        '/update',
        arguments: {
          'isForceUpdate': false,
          'latestVersion': versionService.latestVersion,
          'minimumVersion': versionService.minimumVersion,
        },
      );
      return;
    }
    
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      final pending = DeepLinkService.pendingRoute;
      if (pending != null) {
        DeepLinkService.clearPendingRoute();
        Navigator.of(context).pushReplacementNamed(pending);
      } else {
        Navigator.of(context).pushReplacementNamed('/shell');
      }
    } else if (authState is AuthUnauthenticated) {
      Navigator.of(context).pushReplacementNamed('/login');
    } else if (authState is AuthProfileSetupRequired) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => ProfileSetupScreen(
            userId: authState.userId,
            phone: authState.phone,
          ),
        ),
        (route) => false,
      );
    }
  }

  void _initParticles(Size size) {
    if (_particles.isNotEmpty) return;
    for (int i = 0; i < _particleCount; i++) {
      _particles.add(Particle(
        x: _random.nextDouble() * size.width,
        y: _random.nextDouble() * size.height,
        size: _random.nextDouble() * 3 + 1.5,
        speed: _random.nextDouble() * 0.4 + 0.15,
        opacity: _random.nextDouble() * 0.3,
        maxOpacity: _random.nextDouble() * 0.3 + 0.1,
      ));
    }
  }

  void _updateParticles(Size size) {
    for (var p in _particles) {
      p.y -= p.speed;
      if (p.y < 0) {
        p.y = size.height;
        p.x = _random.nextDouble() * size.width;
        p.opacity = 0;
      } else {
        double heightRatio = p.y / size.height;
        if (heightRatio < 0.2) {
          p.opacity = p.maxOpacity * (heightRatio / 0.2);
        } else if (heightRatio > 0.8) {
          p.opacity = p.maxOpacity * ((1 - heightRatio) / 0.2);
        } else {
          p.opacity = p.maxOpacity;
        }
      }
    }
  }



  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        _checkRedirect();
      },
      child: Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: AppTheme.splashGradient,
            ),
          ),
          
          // Particle System Behind Content
          LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              _initParticles(size);
              return AnimatedBuilder(
                animation: _idleController,
                builder: (context, child) {
                  _updateParticles(size);
                  return CustomPaint(
                    size: size,
                    painter: ParticlePainter(
                      particles: _particles,
                      animationValue: _idleController.value,
                    ),
                  );
                },
              );
            },
          ),
          
          // Main Brand Content & CTAs
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Brand Logo & Text Area
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Animated Logo with Pulsing Glowing Aura
                      FadeTransition(
                        opacity: _logoOpacity,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: RotationTransition(
                            turns: _logoRotation,
                            child: AnimatedBuilder(
                              animation: _idleController,
                              builder: (context, child) {
                                final double bobValue = sin(_idleController.value * pi * 2);
                                final double translationY = bobValue * 8.0;
                                return Transform.translate(
                                  offset: Offset(0, translationY),
                                  child: child,
                                );
                              },
                              child: AnimatedBuilder(
                                animation: _idleController,
                                builder: (context, child) {
                                  final double pulse1 = sin(_idleController.value * pi * 2);
                                  final double scale1 = 1.0 + (pulse1 * 0.10);
                                  final double opacity1 = 0.15 + (pulse1 * 0.05);

                                  final double pulse2 = cos(_idleController.value * pi * 2);
                                  final double scale2 = 1.15 + (pulse2 * 0.15);
                                  final double opacity2 = 0.08 - (pulse2 * 0.03);

                                  return Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      // Outer Aura Ring
                                      Transform.scale(
                                        scale: scale2,
                                        child: Container(
                                          width: 140,
                                          height: 140,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppTheme.accentGold.withValues(alpha: opacity2.clamp(0.0, 1.0)),
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppTheme.accentGold.withValues(alpha: (opacity2 * 0.5).clamp(0.0, 1.0)),
                                                blurRadius: 30,
                                                spreadRadius: 10,
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                      // Inner Aura Ring
                                      Transform.scale(
                                        scale: scale1,
                                        child: Container(
                                          width: 120,
                                          height: 120,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppTheme.accentGold.withValues(alpha: opacity1.clamp(0.0, 1.0)),
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppTheme.accentGold.withValues(alpha: (opacity1 * 0.5).clamp(0.0, 1.0)),
                                                blurRadius: 20,
                                                spreadRadius: 5,
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                      child!,
                                    ],
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: AppTheme.cardBg,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppTheme.accentGold.withValues(alpha: 0.4),
                                      width: 2.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.accentGold.withValues(alpha: 0.15),
                                        blurRadius: 15,
                                        spreadRadius: 2,
                                      )
                                    ],
                                  ),
                                  child: const Text(
                                    '📦',
                                    style: TextStyle(fontSize: 68),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 36),
                      
                      // Animated Title with Gold Gradient Shimmer Sweep
                      FadeTransition(
                        opacity: _titleOpacity,
                        child: AnimatedBuilder(
                          animation: _idleController,
                          builder: (context, child) {
                            final double shimmerVal = _idleController.value;
                            return ShaderMask(
                              shaderCallback: (bounds) {
                                return LinearGradient(
                                  colors: const [
                                    AppTheme.accentGold,
                                    Color(0xFFFFF2CC),
                                    AppTheme.accentGold,
                                    Color(0xFFD4AF37),
                                    AppTheme.accentGold,
                                  ],
                                  stops: const [
                                    0.0,
                                    0.25,
                                    0.5,
                                    0.75,
                                    1.0,
                                  ],
                                  begin: Alignment(-2.0 + shimmerVal * 4.0, -1.0),
                                  end: Alignment(shimmerVal * 4.0, 1.0),
                                ).createShader(bounds);
                              },
                              child: AnimatedBuilder(
                                animation: _letterSpacing,
                                builder: (context, child) {
                                  return Text(
                                    'Parcel Mate',
                                    textAlign: TextAlign.center,
                                    style: AppTheme.displayStyle.copyWith(
                                      fontSize: 42,
                                      letterSpacing: _letterSpacing.value,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Tagline Fade and Slide Up
                      AnimatedBuilder(
                        animation: _introController,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(0, _taglineSlide.value),
                            child: Opacity(
                              opacity: _taglineOpacity.value,
                              child: child,
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text(
                            '“Travel Smart. Earn Extra. Send Cheap.”',
                            style: AppTheme.bodyStyle.copyWith(
                              color: AppTheme.accentBlue,
                              fontStyle: FontStyle.italic,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                  

                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
}
