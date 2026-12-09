import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:nadyasa/core/constants/app_colors.dart';
import 'package:nadyasa/models/doa_model.dart';
import 'package:nadyasa/widgets/impasto_card.dart';

class DoaSlideScreen extends StatefulWidget {
  final String folderId;
  final int initialIndex;

  const DoaSlideScreen({
    super.key,
    required this.folderId,
    this.initialIndex = 0,
  });

  @override
  State< DoaSlideScreen > createState() => _DoaSlideScreenState();
}

class _DoaSlideScreenState extends State< DoaSlideScreen >
    with SingleTickerProviderStateMixin {
  late int _currentIndex;
  Offset _dragOffset = Offset.zero;
  bool _isAnimatingOut = false;

  late AnimationController _animController;
  late Animation< Offset > _offsetAnimation;

  @override
  void initState() {
    super.initState();
    final box = Hive.box< DoaFolderModel >('doa_folders_box');
    final folder = box.get(widget.folderId);
    final total = folder?.items.length ?? 1;
    _currentIndex = widget.initialIndex.clamp(0, max(0, total - 1));

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _offsetAnimation = Tween< Offset >(
      begin: Offset.zero,
      end: Offset.zero,
    ).animate(_animController);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_isAnimatingOut) return;
    setState(() {
      _dragOffset += Offset(details.delta.dx * 1.15, details.delta.dy * 0.45);
    });
  }

  void _onPanEnd(DragEndDetails details, int totalItems) {
    if (_isAnimatingOut) return;
    final screenWidth = MediaQuery.of(context).size.width;
    final velocityX = details.velocity.pixelsPerSecond.dx;

    final bool isSwiped =
        _dragOffset.dx.abs() > screenWidth * 0.18 || velocityX.abs() > 350;

    if (isSwiped && totalItems > 1) {
      final direction = _dragOffset.dx != 0
          ? _dragOffset.dx.sign
          : (velocityX != 0 ? velocityX.sign : -1.0);
      _animateCardOut(direction, totalItems);
    } else {
      _animateCardBack();
    }
  }

  void _animateCardOut(double direction, int totalItems) {
    setState(() => _isAnimatingOut = true);
    HapticFeedback.mediumImpact();

    final screenWidth = MediaQuery.of(context).size.width;
    final targetOffset =
        Offset(direction * screenWidth * 1.5, _dragOffset.dy * 1.1);

    _offsetAnimation = Tween< Offset >(
      begin: _dragOffset,
      end: targetOffset,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutQuart),
    );

    _animController.forward(from: 0).then((_) {
      if (!mounted) return;
      setState(() {
        if (direction < 0) {
          _currentIndex = (_currentIndex + 1) % totalItems;
        } else {
          _currentIndex = (_currentIndex - 1 + totalItems) % totalItems;
        }
        _dragOffset = Offset.zero;
        _isAnimatingOut = false;
      });
    });
  }

  void _animateCardBack() {
    _offsetAnimation = Tween< Offset >(
      begin: _dragOffset,
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutBack),
    );

    _animController.addListener(_syncBackOffset);
    _animController.forward(from: 0).then((_) {
      _animController.removeListener(_syncBackOffset);
      if (mounted) {
        setState(() => _dragOffset = Offset.zero);
      }
    });
  }

  void _syncBackOffset() {
    if (mounted) {
      setState(() => _dragOffset = _offsetAnimation.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box< DoaFolderModel >('doa_folders_box');
    final folder = box.get(widget.folderId);

    if (folder == null || folder.items.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.cloudCream,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: const Center(
          child: Text(
            'Belum ada doa di folder ini',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    final doaList = folder.items;
    final total = doaList.length;
    final safeIndex = _currentIndex.clamp(0, total - 1);
    final nextIndex = (safeIndex + 1) % total;
    final accentColor = AppColors.colorFromHex(folder.colorHex);
    final texturePath = AppColors.textureForHex(folder.colorHex);

    return Scaffold(
      backgroundColor: AppColors.cloudCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              folder.name,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${safeIndex + 1} dari $total',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (total > 1)
                AnimatedBuilder(
                  animation: _animController,
                  builder: (context, child) {
                    final currentDx = _isAnimatingOut
                        ? _offsetAnimation.value.dx
                        : _dragOffset.dx;
                    final progress = (currentDx.abs() / 120).clamp(0.0, 1.0);
                    final scale = 0.94 + (0.06 * progress);
                    final dyOffset = 12.0 * (1.0 - progress);

                    return Transform.translate(
                      offset: Offset(0, dyOffset),
                      child: Transform.scale(
                        scale: scale,
                        child: Opacity(
                          opacity: 0.72 + (0.28 * progress),
                          child: _buildDoaCard(
                            doaList[nextIndex],
                            accentColor,
                            texturePath,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanUpdate: _onPanUpdate,
                onPanEnd: (details) => _onPanEnd(details, total),
                child: AnimatedBuilder(
                  animation: _animController,
                  builder: (context, child) {
                    final offset =
                        _isAnimatingOut ? _offsetAnimation.value : _dragOffset;
                    final angle = (offset.dx / 280) * (pi / 10);

                    return Transform.translate(
                      offset: offset,
                      child: Transform.rotate(
                        angle: angle,
                        child: child,
                      ),
                    );
                  },
                  child: _buildDoaCard(
                    doaList[safeIndex],
                    accentColor,
                    texturePath,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDoaCard(
    DoaItemModel doa,
    Color accentColor,
    String texturePath,
  ) {
    final arabicText = doa.arabicText ?? '';
    final latinText = doa.latinText;
    final translationText = doa.translation ?? '';

    return ImpastoCard(
      textureAsset: texturePath,
      borderRadius: 28,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.6),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    doa.title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (arabicText.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        arabicText,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 26,
                          height: 1.9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (latinText.isNotEmpty) ...[
                    Text(
                      latinText,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (translationText.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        translationText,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          height: 1.55,
                        ),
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