import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/lovy_colors.dart';
import '../../../../core/theme/lovy_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../data/models/memory.dart';
import '../../../../shared/widgets/lovy_image.dart';

/// A memory card in the home coverflow: the cover photo with a
/// bottom scrim carrying the title and date.
class MemoryCoverCard extends StatelessWidget {
  const MemoryCoverCard({super.key, required this.memory, this.onTap});

  final Memory memory;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: c.surface2,
          borderRadius: BorderRadius.circular(LovyRadius.card),
          boxShadow: c.shadowFloat,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            LovyImage(src: memory.cover, fit: BoxFit.cover),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 16.h),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0xA8000000), Color(0x00000000)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      memory.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: LovyType.family,
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFFFFFFF),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      LovyFormat.date(memory.date),
                      style: TextStyle(
                        fontFamily: LovyType.family,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xD9FFFFFF),
                      ),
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
