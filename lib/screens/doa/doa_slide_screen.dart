import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nadyasa/core/constants/app_colors.dart';
import 'package:nadyasa/models/doa_model.dart';
import 'package:nadyasa/widgets/impasto_card.dart';

class DoaSlideScreen extends StatefulWidget {
  final String folderTitle;
  final String hexColor;
  final List< DoaItemModel > doaList;
  final int initialIndex;

  const DoaSlideScreen({
    super.key,
    required this.folderTitle,
    required this.hexColor,
    required this.doaList,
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
    _currentIndex = widget.initialIndex.clamp(0, widget.doaList.length - 1);
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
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
      _dragOffset += details.delta;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_isAnimatingOut) return;
    final screenWidth = MediaQuery.of(context).size.width;
    final velocityX = details.velocity.pixelsPerSecond.dx;

    // Ambang batas jarak tarik atau kecepatan flick ("sat-set")
    final bool isSwiped =
        _dragOffset.dx.abs() > screenWidth * 0.25 || velocityX.abs() > 650;

    if (isSwiped && widget.doaList.length > 1) {
      final direction = _dragOffset.dx != 0
          ? _dragOffset.dx.sign
          : (velocityX != 0 ? velocityX.sign : 1.0);
      _animateCardOut(direction);
    } else {
      _animateCardBack();
    }
  }

  void _animateCardOut(double direction) {
    setState(() => _isAnimatingOut = true);
    HapticFeedback.lightImpact();

    final screenWidth = MediaQuery.of(context).size.width;
    final targetOffset =
        Offset(direction * screenWidth * 1.4, _dragOffset.dy * 1.2);

    _offsetAnimation = Tween< Offset >(
      begin: _dragOffset,
      end: targetOffset,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );

    _animController.forward(from: 0).then((_) {
      if (!mounted) return;
      setState(() {
        if (direction < 0) {
          // Geser kiri -> Doa berikutnya
          _currentIndex = (_currentIndex + 1) % widget.doaList.length;
        } else {
          // Geser kanan -> Doa sebelumnya
          _currentIndex =
              (_currentIndex - 1 + widget.doaList.length) % widget.doaList.length;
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
    final accentColor = AppColors.colorFromHex(widget.hexColor);
    final texturePath = AppColors.textureForHex(widget.hexColor);
    final total = widget.doaList.length;
    final nextIndex = (_currentIndex + 1) % total;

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
              widget.folderTitle,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${_currentIndex + 1} dari $total',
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
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Layer belakang: Kartu berikutnya sudah mengintip di tumpukan
                    if (total > 1)
                      AnimatedBuilder(
                        animation: _animController,
                        builder: (context, child) {
                          final currentDx = _isAnimatingOut
                              ? _offsetAnimation.value.dx
                              : _dragOffset.dx;
                          final progress =
                              (currentDx.abs() / 160).clamp(0.0, 1.0);
                          final scale = 0.93 + (0.07 * progress);
                          final dyOffset = 14.0 * (1.0 - progress);

                          return Transform.translate(
                            offset: Offset(0, dyOffset),
                            child: Transform.scale(
                              scale: scale,
                              child: Opacity(
                                opacity: 0.65 + (0.35 * progress),
                                child: _buildDoaCard(
                                  widget.doaList[nextIndex],
                                  accentColor,
                                  texturePath,
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                    // Layer depan: Kartu aktif yang bisa di-swipe cepat
                    GestureDetector(
                      onPanUpdate: _onPanUpdate,
                      onPanEnd: _onPanEnd,
                      child: AnimatedBuilder(
                        animation: _animController,
                        builder: (context, child) {
                          final offset = _isAnimatingOut
                              ? _offsetAnimation.value
                              : _dragOffset;
                          final angle = (offset.dx / 320) * (pi / 11);

                          return Transform.translate(
                            offset: offset,
                            child: Transform.rotate(
                              angle: angle,
                              child: child,
                            ),
                          );
                        },
                        child: _buildDoaCard(
                          widget.doaList[_currentIndex],
                          accentColor,
                          texturePath,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Navigasi tombol cepat & petunjuk gesture di bawah
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _circleActionButton(
                    icon: Icons.arrow_back_rounded,
                    color: accentColor,
                    onTap: total > 1 && !_isAnimatingOut
                        ? () => _animateCardOut(1.0)
                        : null,
                  ),
                  const Text(
                    'Geser kartu kiri / kanan',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  _circleActionButton(
                    icon: Icons.arrow_forward_rounded,
                    color: accentColor,
                    onTap: total > 1 && !_isAnimatingOut
                        ? () => _animateCardOut(-1.0)
                        : null,
                  ),
                ],
              ),
            ),
          ],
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
          // Header judul doa di dalam kartu
          Row(
            children: [
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(20),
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

          // Konten Arab, Latin, dan Arti (tetap bisa di-scroll jika doa panjang)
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

  Widget _circleActionButton({
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Material(
      color: AppColors.cardWhite,
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: color.withValues(alpha: 0.35),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Icon(
            icon,
            color:
                onTap != null ? AppColors.textPrimary : AppColors.textSecondary,
            size: 22,
          ),
        ),
      ),
    );
  }
}