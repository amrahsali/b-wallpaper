import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_wallpaper_manager/flutter_wallpaper_manager.dart';

import 'package:bwallpaper/constants/app_theme.dart';
import 'package:bwallpaper/models/wallpaper_model.dart';
import 'package:bwallpaper/services/wallpaper_service.dart';

class PreviewScreen extends StatefulWidget {
  final WallpaperModel wallpaper;
  const PreviewScreen({super.key, required this.wallpaper});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  bool _showUI = true;
  bool _busy = false;

  // ── helpers ──────────────────────────────────────────────────────────────

  void _toggle() => setState(() => _showUI = !_showUI);

  void _snack(String msg, {bool ok = true}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.inter()),
      backgroundColor: ok ? const Color(0xFF1A3A1A) : const Color(0xFF3A1A1A),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceVariant,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Wallpaper',
          style: GoogleFonts.rajdhani(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20)),
        content: Text('Remove this wallpaper from your list?',
          style: GoogleFonts.inter(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel', style: GoogleFonts.inter(color: AppColors.textSecondary))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Delete', style: GoogleFonts.inter(color: Colors.redAccent))),
        ],
      ),
    );
    if (confirm == true && mounted) {
      Navigator.pop(context, 'delete');
    }
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final ok = await WallpaperService.saveToGallery(widget.wallpaper.imageUrl);
    setState(() => _busy = false);
    _snack(ok ? '✅ Saved to gallery!' : '❌ Failed to save', ok: ok);
  }

  Future<void> _setWallpaper(int location) async {
    Navigator.pop(context); // close bottom sheet
    setState(() => _busy = true);

    if (!Platform.isAndroid) {
      // iOS: save + explain
      await WallpaperService.saveToGallery(widget.wallpaper.imageUrl);
      setState(() => _busy = false);
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: AppColors.surfaceVariant,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Set as Wallpaper',
            style: GoogleFonts.rajdhani(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20)),
          content: Text(
            'Image saved to Photos.\n\nOpen Settings → Wallpaper → Choose a New Wallpaper to set it.',
            style: GoogleFonts.inter(color: AppColors.textSecondary, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Got it', style: GoogleFonts.inter(color: AppColors.primary)),
            ),
          ],
        ),
      );
      return;
    }

    final ok = await WallpaperService.setAsWallpaper(widget.wallpaper.imageUrl, location);
    setState(() => _busy = false);
    _snack(ok ? '✅ Wallpaper set!' : '❌ Failed to set wallpaper', ok: ok);
  }

  void _showLocationSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceVariant,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
            decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Text('Set Wallpaper',
            style: GoogleFonts.rajdhani(
              fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 6),
          Text('Choose where to apply', style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          _locationTile(Icons.home_outlined, 'Home Screen',
              () => _setWallpaper(WallpaperManager.HOME_SCREEN)),
          const SizedBox(height: 12),
          _locationTile(Icons.lock_outline, 'Lock Screen',
              () => _setWallpaper(WallpaperManager.LOCK_SCREEN)),
          const SizedBox(height: 12),
          _locationTile(Icons.phone_android, 'Both Screens',
              () => _setWallpaper(WallpaperManager.BOTH_SCREEN)),
        ]),
      ),
    );
  }

  Widget _locationTile(IconData icon, String label, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(children: [
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF00FF87), Color(0xFF00C853)]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.black, size: 22),
            ),
            const SizedBox(width: 16),
            Text(label,
              style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
            const Spacer(),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ]),
        ),
      );

  // ── BUILD ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggle,
        child: Stack(fit: StackFit.expand, children: [
          // ── Full-screen image ──
          Hero(
            tag: widget.wallpaper.id,
            child: widget.wallpaper.isLocal
              ? Image.file(
                  File(widget.wallpaper.imageUrl),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: AppColors.background,
                    child: Center(child: Icon(Icons.broken_image_outlined, size: 60, color: Colors.white24)),
                  ),
                )
              : CachedNetworkImage(
                  imageUrl: widget.wallpaper.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => const ColoredBox(
                    color: AppColors.background,
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    ),
                  ),
                  errorWidget: (_, __, ___) => const ColoredBox(
                    color: AppColors.background,
                    child: Center(child: Icon(Icons.broken_image_outlined, size: 60, color: Colors.white24)),
                  ),
                ),
          ),

          // ── Busy overlay ──
          if (_busy)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
            ),

          // ── Top bar ──
          AnimatedOpacity(
            opacity: _showUI ? 1 : 0,
            duration: const Duration(milliseconds: 280),
            child: IgnorePointer(ignoring: !_showUI,
              child: Positioned(
                top: 0, left: 0, right: 0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 8, 16, 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.black.withOpacity(0.75), Colors.transparent],
                    ),
                  ),
                  child: Row(children: [
                    _iconBtn(Icons.arrow_back, () => Navigator.pop(context)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(widget.wallpaper.style,
                        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.black)),
                    ),
                  ]),
                ),
              ),
            ),
          ),

          // ── Bottom action bar ──
          AnimatedOpacity(
            opacity: _showUI ? 1 : 0,
            duration: const Duration(milliseconds: 280),
            child: IgnorePointer(ignoring: !_showUI,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  padding: EdgeInsets.fromLTRB(20, 28, 20, MediaQuery.of(context).padding.bottom + 24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter, end: Alignment.topCenter,
                      colors: [Colors.black.withOpacity(0.9), Colors.transparent],
                    ),
                  ),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    // Prompt text
                    Text(widget.wallpaper.prompt,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 13, color: Colors.white70, height: 1.4,
                      )),
                    const SizedBox(height: 20),
                    // Action buttons
                    Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                      _iconBtn(Icons.delete_outline, _delete, iconColor: Colors.redAccent),
                      _actionBtn(Icons.download_rounded, 'Save', _save),
                      _actionBtn(Icons.wallpaper, 'Set', _showLocationSheet, primary: true),
                    ]),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap, {Color iconColor = Colors.white}) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: iconColor, size: 20),
    ),
  );

  Widget _actionBtn(IconData icon, String label, VoidCallback onTap, {bool primary = false}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            gradient: primary
                ? const LinearGradient(colors: [Color(0xFF00FF87), Color(0xFF00C853)])
                : null,
            color: primary ? null : Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
            boxShadow: primary
                ? [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 18, spreadRadius: 2)]
                : null,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: primary ? Colors.black : Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(label,
              style: GoogleFonts.inter(
                fontSize: 14, fontWeight: FontWeight.w700,
                color: primary ? Colors.black : Colors.white,
              )),
          ]),
        ),
      );
}
