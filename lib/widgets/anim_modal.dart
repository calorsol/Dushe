import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../constants/theme.dart';
import '../models/expense_record.dart';

class AnimModal extends StatefulWidget {
  final String comment;
  final EmotionTag emotion;
  final VoidCallback onClose;

  const AnimModal({
    super.key,
    required this.comment,
    required this.emotion,
    required this.onClose,
  });

  static Future<void> show(
    BuildContext context, {
    required String comment,
    required EmotionTag emotion,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0xD402030A),
      builder: (ctx) => AnimModal(
        comment: comment,
        emotion: emotion,
        onClose: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  @override
  State<AnimModal> createState() => _AnimModalState();
}

class _AnimModalState extends State<AnimModal>
    with TickerProviderStateMixin {
  late AnimationController _entryController;
  late AnimationController _loopController;
  late Animation<double> _scaleAnim;
  late Animation<double> _opacityAnim;
  late Animation<Offset> _slideAnim;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _entryDone = false;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _scaleAnim = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.elasticOut),
    );

    _opacityAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0, 0.5, curve: Curves.easeOut),
      ),
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 28),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.elasticOut),
    );

    _entryController.forward().then((_) {
      setState(() => _entryDone = true);
      _playSound();
      _loopController.repeat();
    });
  }

  Future<void> _playSound() async {
    try {
      final soundFile = switch (widget.emotion) {
        EmotionTag.angry => 'sounds/angry.wav',
        EmotionTag.sarcastic => 'sounds/sarcastic.wav',
        EmotionTag.gentle => 'sounds/gentle.wav',
        EmotionTag.shocked => 'sounds/shocked.wav',
      };
      await _audioPlayer.play(AssetSource(soundFile));
    } catch (_) {
      // 音效加载失败时静默跳过
    }
  }

  @override
  void dispose() {
    _entryController.dispose();
    _loopController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Color get _glowColor => switch (widget.emotion) {
        EmotionTag.angry => AppTheme.angryColor.withOpacity(0.4),
        EmotionTag.sarcastic => AppTheme.sarcasticColor.withOpacity(0.34),
        EmotionTag.gentle => AppTheme.gentleColor.withOpacity(0.3),
        EmotionTag.shocked => AppTheme.shockedColor.withOpacity(0.34),
      };

  RadialGradient get _bgGradient => switch (widget.emotion) {
        EmotionTag.angry => const RadialGradient(
            colors: [Color(0xFF5D191F), Color(0xFF18090D)],
          ),
        EmotionTag.sarcastic => const RadialGradient(
            colors: [Color(0xFF3C1A57), Color(0xFF110918)],
          ),
        EmotionTag.gentle => const RadialGradient(
            colors: [Color(0xFF52223F), Color(0xFF150B17)],
          ),
        EmotionTag.shocked => const RadialGradient(
            colors: [Color(0xFF584313), Color(0xFF17120A)],
          ),
      };

  String get _emotionEmoji => switch (widget.emotion) {
        EmotionTag.angry => '🔥',
        EmotionTag.sarcastic => '😏',
        EmotionTag.gentle => '💕',
        EmotionTag.shocked => '⚡',
      };

  String get _emotionChar => switch (widget.emotion) {
        EmotionTag.angry => '怒',
        EmotionTag.sarcastic => '哼',
        EmotionTag.gentle => '暖',
        EmotionTag.shocked => '惊',
      };

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return AnimatedBuilder(
      animation: Listenable.merge([_entryController, _loopController]),
      builder: (context, child) {
        // 震动效果（愤怒）
        double shakeX = 0;
        if (widget.emotion == EmotionTag.angry && _entryDone) {
          shakeX = sin(_loopController.value * pi * 10) * 3;
        }

        // 脉冲效果（震惊）
        double pulseScale = 1.0;
        if (widget.emotion == EmotionTag.shocked && _entryDone) {
          pulseScale = 1.0 + sin(_loopController.value * pi * 2) * 0.018;
        }

        return Center(
          child: Transform.translate(
            offset: Offset(shakeX, _slideAnim.value.dy),
            child: Transform.scale(
              scale: _scaleAnim.value * pulseScale,
              child: Opacity(
                opacity: _opacityAnim.value,
                child: Container(
                  width: size.width * 0.92,
                  constraints: BoxConstraints(
                    minHeight: size.height * 0.6,
                    maxWidth: 820,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: _bgGradient,
                    boxShadow: [
                      BoxShadow(
                        color: _glowColor,
                        blurRadius: 65,
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 40,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // 情绪标签
                      Text(
                        widget.emotion.label.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 3,
                          color: Color(0xFFFDA4AF),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 情绪图标
                      Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          color: Colors.white.withOpacity(0.12),
                        ),
                        child: Center(
                          child: Text(
                            _emotionChar,
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // 评价文字
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 610),
                        child: Text(
                          widget.comment,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            height: 1.5,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 36),

                      // 粒子装饰
                      SizedBox(
                        height: 40,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (i) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Opacity(
                                opacity: 0.3 + (i * 0.1),
                                child: Text(
                                  _emotionEmoji,
                                  style: const TextStyle(fontSize: 22),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // 关闭按钮
                      SizedBox(
                        width: 152,
                        height: 50,
                        child: TextButton(
                          onPressed: widget.onClose,
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: Colors.white.withOpacity(0.17),
                              ),
                            ),
                          ),
                          child: const Text(
                            '朕知道了',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
