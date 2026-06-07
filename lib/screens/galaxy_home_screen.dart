import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../data/content_repository.dart';
import '../data/progress_repository.dart';
import '../domain/models/content_models.dart';
import '../domain/models/progress_models.dart';
import '../services/sound_service.dart';
import 'colors_planet_screen.dart';
import 'numbers_screen.dart';
import 'planet_hub_screen.dart';

class GalaxyHomeScreen extends StatefulWidget {
  const GalaxyHomeScreen({super.key});

  @override
  State<GalaxyHomeScreen> createState() => _GalaxyHomeScreenState();
}

class _GalaxyHomeScreenState extends State<GalaxyHomeScreen> {
  final _contentRepo = ContentRepository();
  final _progressRepo = ProgressRepository();
  late Future<List<_PlanetEntry>> _planetsFuture;
  AgeGroup _ageGroup = AgeGroup.threeToFive;
  bool _musicOn = SoundService.isMusicOn;

  @override
  void initState() {
    super.initState();
    _planetsFuture = _loadPlanets();
    _loadAge();
  }

  Future<void> _loadAge() async {
    final stored = await _progressRepo.loadAgeGroup();
    if (stored != null && mounted) {
      setState(() {
        _ageGroup = stored;
      });
    }
  }

  Future<List<_PlanetEntry>> _loadPlanets() async {
    final categories = await _contentRepo.loadCategories();
    final progresses = await Future.wait(
      categories.map((c) => _progressRepo.loadProgress(c.id)),
    );
    return [
      for (var i = 0; i < categories.length; i++)
        _PlanetEntry(categories[i], progresses[i]),
    ];
  }

  Future<void> _toggleMusic() async {
    await SoundService.toggleBackgroundMusic();
    setState(() {
      _musicOn = SoundService.isMusicOn;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _PlayfulBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _GalaxyHeader(
                    ageGroup: _ageGroup,
                    onMusicToggle: _toggleMusic,
                    musicOn: _musicOn,
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: FutureBuilder<List<_PlanetEntry>>(
                      future: _planetsFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'Content missing. Check assets/content.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.white70),
                            ),
                          );
                        }
                        final planets = snapshot.data ?? [];
                        return GridView.builder(
                          padding: const EdgeInsets.only(bottom: 24),
                          itemCount: planets.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                                childAspectRatio: 0.9,
                              ),
                          itemBuilder: (context, index) {
                            final entry = planets[index];
                            final planetKey = GlobalKey();
                            return _PlanetIconButton(
                              planetKey: planetKey,
                              entry: entry,
                              index: index,
                              onTap: () async {
                                await _handlePlanetTap(planetKey, entry);
                              },
                            );
                          },
                        );
                      },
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

  Future<void> _handlePlanetTap(GlobalKey planetKey, _PlanetEntry entry) async {
    if (!mounted) return;
    if (entry.category.id == 'colors') {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const ColorsPlanetScreen()));
    } else if (entry.category.id == 'numbers') {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const NumbersScreen()));
    } else {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              PlanetHubScreen(category: entry.category, ageGroup: _ageGroup),
        ),
      );
    }
    if (!mounted) return;
    setState(() {
      _planetsFuture = _loadPlanets();
    });
  }
}

class _PlanetEntry {
  final Category category;
  final PlanetProgress progress;

  const _PlanetEntry(this.category, this.progress);
}

class _PlanetIconButton extends StatefulWidget {
  const _PlanetIconButton({
    required this.planetKey,
    required this.entry,
    required this.index,
    required this.onTap,
  }) : super(key: planetKey);

  final GlobalKey planetKey;
  final _PlanetEntry entry;
  final int index;
  final VoidCallback onTap;

  @override
  State<_PlanetIconButton> createState() => _PlanetIconButtonState();
}

class _PlanetIconButtonState extends State<_PlanetIconButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  AnimationController? _pulseController;
  Animation<double>? _pulse;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController!, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController?.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final percent = (widget.entry.progress.stars / 3).clamp(0.0, 1.0);
    final accentStart = _parseColor(widget.entry.category.accentStart);
    final accentEnd = _parseColor(widget.entry.category.accentEnd);

    return GestureDetector(
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _pressed ? 1.08 : 1.0,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutBack,
            child: AnimatedRotation(
              turns: _pressed ? -0.01 : 0.0,
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOut,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _pulse ?? const AlwaysStoppedAnimation(1.0),
                    builder: (context, child) {
                      final pulseScale = _pulse?.value ?? 1.0;
                      return Transform.scale(scale: pulseScale, child: child);
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 116,
                          height: 116,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [accentStart, accentEnd],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: accentEnd.withAlpha(110),
                                blurRadius: 16,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withAlpha(26),
                            border: Border.all(
                              color: Colors.white.withAlpha(90),
                            ),
                          ),
                        ),
                        _PlanetSymbol(
                          icon: widget.entry.category.icon,
                          emoji: widget.entry.category.emoji,
                        ),
                        Positioned(
                          bottom: 12,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(70),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: List.generate(
                                3,
                                (i) => Icon(
                                  Icons.star,
                                  size: 14,
                                  color: i < widget.entry.progress.stars
                                      ? Colors.yellow.shade300
                                      : Colors.white24,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.entry.category.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 120,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: percent,
                        minHeight: 6,
                        backgroundColor: Colors.white.withAlpha(28),
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 220.ms, delay: (widget.index * 40).ms)
        .slideY(begin: 0.08, curve: Curves.easeOutBack);
  }
}

class _GalaxyHeader extends StatelessWidget {
  const _GalaxyHeader({
    required this.ageGroup,
    required this.onMusicToggle,
    required this.musicOn,
  });

  final AgeGroup ageGroup;
  final VoidCallback onMusicToggle;
  final bool musicOn;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'EduKids Galaxy',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap a planet to explore',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
            ),
          ],
        ),
        const Spacer(),
        IconButton(
          tooltip: musicOn ? 'Pause music' : 'Play music',
          onPressed: onMusicToggle,
          icon: Icon(
            musicOn ? Icons.music_note_rounded : Icons.music_off_rounded,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _PlayfulBackground extends StatelessWidget {
  const _PlayfulBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0A1124), Color(0xFF0C162E), Color(0xFF0E1C38)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Faint distant planets that stay behind content
          Positioned(
            bottom: 80,
            right: -30,
            child: _DistantPlanet(
              size: 150,
              start: const Color(0xFF7EEFC6),
              end: const Color(0xFF4FBFB5),
              opacity: 0.14,
            ),
          ),
          Positioned(
            bottom: 20,
            left: 40,
            child: _DistantPlanet(
              size: 110,
              start: const Color(0xFFCBB8FF),
              end: const Color(0xFF8D9BFF),
              opacity: 0.12,
            ),
          ),
          // Stars
          Positioned.fill(
            child: IgnorePointer(
              child: Stack(
                children: [
                  _StarField(
                    stars: const [
                      Offset(0.15, 0.2),
                      Offset(0.35, 0.1),
                      Offset(0.6, 0.18),
                      Offset(0.8, 0.12),
                      Offset(0.25, 0.45),
                      Offset(0.55, 0.38),
                      Offset(0.75, 0.42),
                      Offset(0.18, 0.72),
                      Offset(0.42, 0.68),
                      Offset(0.62, 0.76),
                      Offset(0.82, 0.62),
                    ],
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

class _StarField extends StatelessWidget {
  const _StarField({required this.stars});

  final List<Offset> stars;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            for (final offset in stars)
              Positioned(
                left: constraints.maxWidth * offset.dx,
                top: constraints.maxHeight * offset.dy,
                child: Container(
                  width: 3,
                  height: 3,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(200),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.white24,
                        blurRadius: 6,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DistantPlanet extends StatelessWidget {
  const _DistantPlanet({
    required this.size,
    required this.start,
    required this.end,
    this.opacity = 0.15,
  });

  final double size;
  final Color start;
  final Color end;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final alpha = (opacity * 255).clamp(0, 255).round();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [start.withAlpha(alpha), end.withAlpha(alpha)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: end.withAlpha((80 * opacity).round()),
            blurRadius: 30,
            spreadRadius: 18,
          ),
        ],
      ),
    );
  }
}

IconData _resolveIcon(String icon) {
  switch (icon) {
    case 'color_lens':
      return Icons.color_lens;
    case 'abc':
      return Icons.abc;
    case 'family_restroom':
      return Icons.family_restroom;
    case 'emoji_nature':
      return Icons.emoji_nature;
    case 'calendar_month':
      return Icons.calendar_month;
    case 'explore':
      return Icons.explore;
    case 'face':
      return Icons.face;
    case 'numbers':
      return Icons.pin;
    case 'bolt':
      return Icons.bolt;
    case 'swap_horiz':
      return Icons.swap_horiz;
    default:
      return Icons.public;
  }
}

class _PlanetSymbol extends StatelessWidget {
  const _PlanetSymbol({required this.icon, this.emoji});

  final String icon;
  final String? emoji;

  @override
  Widget build(BuildContext context) {
    if (emoji != null && emoji!.isNotEmpty) {
      return Text(emoji!, style: const TextStyle(fontSize: 36));
    }
    return Icon(_resolveIcon(icon), color: Colors.white, size: 42);
  }
}

Color _parseColor(String hex) {
  final cleaned = hex.replaceAll('#', '');
  final value = int.tryParse(cleaned, radix: 16) ?? 0xFFFFFF;
  return Color(0xFF000000 | value);
}
