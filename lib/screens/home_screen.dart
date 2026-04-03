import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:image_picker/image_picker.dart';

import 'package:bwallpaper/constants/app_theme.dart';
import 'package:bwallpaper/constants/football_prompts.dart';
import 'package:bwallpaper/models/wallpaper_model.dart';
import 'package:bwallpaper/services/ai_service.dart';
import 'package:bwallpaper/screens/preview_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final _promptCtrl = TextEditingController();
  final List<WallpaperModel> _wallpapers = [];
  bool _isGenerating = false;
  bool _showFavoritesOnly = false;
  String _selectedStyle = 'Cinematic';
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    _promptCtrl.dispose();
    super.dispose();
  }

  Future<void> _generate({String? quick}) async {
    final prompt = quick ?? _promptCtrl.text.trim();
    if (prompt.isEmpty) {
      _snack('Please enter a prompt or tap a quick preset ⚽');
      return;
    }
    setState(() => _isGenerating = true);

    final url = AiService.buildUrl(prompt: prompt, style: _selectedStyle);
    final wp = WallpaperModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      imageUrl: url,
      prompt: prompt,
      style: _selectedStyle,
      createdAt: DateTime.now(),
    );

    setState(() {
      _wallpapers.insert(0, wp);
      _isGenerating = false;
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final wp = WallpaperModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        imageUrl: pickedFile.path,
        prompt: 'Imported Wallpaper',
        style: 'Local',
        createdAt: DateTime.now(),
      );
      setState(() => _wallpapers.insert(0, wp));
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.inter()),
      backgroundColor: AppColors.surfaceVariant,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  // ─── BUILD ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(slivers: [
        _appBar(),
        SliverToBoxAdapter(child: _promptInput()),
        SliverToBoxAdapter(child: _quickPrompts()),
        SliverToBoxAdapter(child: _styleSelector()),
        SliverToBoxAdapter(child: _generateBtn()),
        if (_isGenerating) SliverToBoxAdapter(child: _generatingShimmer()),
        if (_wallpapers.isNotEmpty) SliverToBoxAdapter(child: _grid()),
        if (_wallpapers.isEmpty && !_isGenerating && !_showFavoritesOnly) SliverToBoxAdapter(child: _empty()),
      ]),
      floatingActionButton: FloatingActionButton(
        onPressed: _pickImage,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_photo_alternate, color: Colors.black),
      ),
    );
  }

  // ─── APP BAR ──────────────────────────────────────────────────────────────
  Widget _appBar() => SliverAppBar(
    pinned: true,
    floating: true,
    backgroundColor: AppColors.background,
    expandedHeight: 100,
    flexibleSpace: FlexibleSpaceBar(
      titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      title: Row(children: [
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [Color(0xFF00FF87), Color(0xFF00C853)]),
            boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 12)],
          ),
          child: const Icon(Icons.sports_soccer, color: Colors.black, size: 20),
        ),
        const SizedBox(width: 10),
        Text('BWALLPAPER',
          style: GoogleFonts.rajdhani(
            fontSize: 22, fontWeight: FontWeight.w900,
            color: Colors.white, letterSpacing: 3,
          )),
      ]),
    ),
    actions: [
      IconButton(
        onPressed: () => setState(() => _showFavoritesOnly = !_showFavoritesOnly),
        icon: Icon(_showFavoritesOnly ? Icons.favorite : Icons.favorite_border, color: AppColors.primary),
      ),
    ],
  );

  // ─── PROMPT INPUT ─────────────────────────────────────────────────────────
  Widget _promptInput() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Describe Your Wallpaper',
        style: GoogleFonts.rajdhani(
          fontSize: 20, fontWeight: FontWeight.w700,
          color: Colors.white, letterSpacing: 1,
        )),
      const SizedBox(height: 12),
      TextField(
        controller: _promptCtrl,
        maxLines: 3,
        style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.surfaceVariant,
          hintText: 'e.g. Ronaldo bicycle kick, golden stadium lights, cinematic...',
          hintStyle: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 13),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
          suffixIcon: IconButton(
            icon: const Icon(Icons.clear, color: AppColors.textSecondary),
            onPressed: () => _promptCtrl.clear(),
          ),
        ),
      ),
    ]),
  );

  // ─── QUICK PROMPTS ────────────────────────────────────────────────────────
  Widget _quickPrompts() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        child: Text('Quick Prompts',
          style: GoogleFonts.inter(
            fontSize: 13, fontWeight: FontWeight.w600,
            color: AppColors.textSecondary, letterSpacing: 0.5,
          )),
      ),
      SizedBox(
        height: 44,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: FootballPrompts.quickPrompts.length,
          itemBuilder: (_, i) {
            final p = FootballPrompts.quickPrompts[i];
            return GestureDetector(
              onTap: () => _generate(quick: p['prompt']),
              child: Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(p['label']!,
                  style: GoogleFonts.inter(
                    fontSize: 13, color: Colors.white, fontWeight: FontWeight.w500,
                  )),
              ),
            );
          },
        ),
      ),
    ],
  );

  // ─── STYLE SELECTOR ───────────────────────────────────────────────────────
  Widget _styleSelector() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
        child: Text('Art Style',
          style: GoogleFonts.inter(
            fontSize: 13, fontWeight: FontWeight.w600,
            color: AppColors.textSecondary, letterSpacing: 0.5,
          )),
      ),
      SizedBox(
        height: 44,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: FootballPrompts.styleOptions.length,
          itemBuilder: (_, i) {
            final s = FootballPrompts.styleOptions[i];
            final sel = s == _selectedStyle;
            return GestureDetector(
              onTap: () => setState(() => _selectedStyle = s),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  gradient: sel ? const LinearGradient(colors: [Color(0xFF00FF87), Color(0xFF00C853)]) : null,
                  color: sel ? null : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: sel ? Colors.transparent : AppColors.border),
                  boxShadow: sel
                      ? [BoxShadow(color: AppColors.primary.withOpacity(0.35), blurRadius: 12, spreadRadius: 2)]
                      : null,
                ),
                child: Text(s,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: sel ? Colors.black : AppColors.textSecondary,
                    fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                  )),
              ),
            );
          },
        ),
      ),
    ],
  );

  // ─── GENERATE BUTTON ──────────────────────────────────────────────────────
  Widget _generateBtn() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 22, 16, 8),
    child: AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) => GestureDetector(
        onTap: _isGenerating ? null : () => _generate(),
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            gradient: _isGenerating
                ? const LinearGradient(colors: [Color(0xFF1A1A2E), Color(0xFF1A1A2E)])
                : LinearGradient(colors: [
                    Color.lerp(const Color(0xFF00FF87), const Color(0xFF00E676), _pulse.value)!,
                    const Color(0xFF00C853),
                  ]),
            borderRadius: BorderRadius.circular(18),
            boxShadow: _isGenerating
                ? null
                : [BoxShadow(
                    color: AppColors.primary.withOpacity(0.3 + 0.2 * _pulse.value),
                    blurRadius: 20 + 10 * _pulse.value,
                    spreadRadius: 2,
                  )],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _isGenerating
                ? const SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ))
                : const Icon(Icons.auto_awesome, color: Colors.black, size: 26),
            const SizedBox(width: 12),
            Text(_isGenerating ? 'Generating...' : 'Generate Wallpaper',
              style: GoogleFonts.rajdhani(
                fontSize: 19, fontWeight: FontWeight.w800,
                color: _isGenerating ? AppColors.primary : Colors.black,
                letterSpacing: 1,
              )),
          ]),
        ),
      ),
    ),
  );

  // ─── GENERATING SHIMMER ───────────────────────────────────────────────────
  Widget _generatingShimmer() => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(children: [
      Shimmer.fromColors(
        baseColor: AppColors.surfaceVariant,
        highlightColor: const Color(0xFF2A2A4A),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: const SizedBox(height: 280, width: double.infinity, child: ColoredBox(color: Colors.white)),
        ),
      ),
      const SizedBox(height: 14),
      Text('Creating your masterpiece…',
        style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14)),
    ]),
  );

  // ─── GRID ─────────────────────────────────────────────────────────────────
  Widget _grid() {
    final displayList = _showFavoritesOnly ? _wallpapers.where((w) => w.isFavorite).toList() : _wallpapers;
    if (displayList.isEmpty && _showFavoritesOnly) {
      return Padding(
        padding: const EdgeInsets.all(40),
        child: Center(child: Text('No favorites yet 💔', style: GoogleFonts.inter(color: Colors.white54, fontSize: 16))),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(_showFavoritesOnly ? 'Favorite Wallpapers' : 'Your Wallpapers',
            style: GoogleFonts.rajdhani(
              fontSize: 20, fontWeight: FontWeight.w700,
              color: Colors.white, letterSpacing: 1,
            )),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('${displayList.length}',
              style: GoogleFonts.inter(
                fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w700,
              )),
          ),
        ]),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.58,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: displayList.length,
          itemBuilder: (_, i) => _card(displayList[i]),
        ),
      ]),
    );
  }

  // ─── WALLPAPER CARD ───────────────────────────────────────────────────────
  Widget _card(WallpaperModel wp) => GestureDetector(
    onTap: () async {
      final res = await Navigator.push(context, MaterialPageRoute(
        builder: (_) => PreviewScreen(wallpaper: wp),
      ));
      if (res == 'delete') {
        setState(() => _wallpapers.remove(wp));
      }
    },
    child: Hero(
      tag: wp.id,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 14, offset: const Offset(0, 6))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(fit: StackFit.expand, children: [
            wp.isLocal
              ? Image.file(
                  File(wp.imageUrl),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: AppColors.surfaceVariant,
                    child: Center(child: Icon(Icons.broken_image_outlined, color: Colors.white30, size: 40)),
                  ),
                )
              : CachedNetworkImage(
                  imageUrl: wp.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Shimmer.fromColors(
                    baseColor: AppColors.surfaceVariant,
                    highlightColor: const Color(0xFF2A2A4A),
                    child: const ColoredBox(color: Colors.white),
                  ),
                  errorWidget: (_, __, ___) => const ColoredBox(
                    color: AppColors.surfaceVariant,
                    child: Center(child: Icon(Icons.broken_image_outlined, color: Colors.white30, size: 40)),
                  ),
                ),
            // Bottom gradient
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(
                height: 90,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter, end: Alignment.topCenter,
                    colors: [Colors.black.withOpacity(0.85), Colors.transparent],
                  ),
                ),
              ),
            ),
            // Style badge
            Positioned(
              top: 10, left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(wp.style,
                  style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.black)),
              ),
            ),
            // Bottom row
            Positioned(
              bottom: 10, left: 10, right: 10,
              child: Row(children: [
                Expanded(
                  child: Text(
                    wp.prompt.length > 28 ? '${wp.prompt.substring(0, 28)}…' : wp.prompt,
                    style: GoogleFonts.inter(fontSize: 10, color: Colors.white70),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => wp.isFavorite = !wp.isFavorite),
                  child: Icon(
                    wp.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: wp.isFavorite ? Colors.redAccent : Colors.white70,
                    size: 20,
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    ),
  ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.9, 0.9));

  // ─── EMPTY STATE ──────────────────────────────────────────────────────────
  Widget _empty() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 40),
    child: Column(children: [
      Container(
        width: 120, height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [AppColors.primary.withOpacity(0.12), Colors.transparent],
          ),
        ),
        child: Icon(Icons.sports_soccer, size: 64, color: AppColors.primary.withOpacity(0.45)),
      ),
      const SizedBox(height: 24),
      Text('No wallpapers yet',
        style: GoogleFonts.rajdhani(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white54)),
      const SizedBox(height: 8),
      Text(
        'Type a description or tap a quick prompt\nto generate your first AI wallpaper',
        style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary, height: 1.6),
        textAlign: TextAlign.center,
      ),
    ]),
  );
}
