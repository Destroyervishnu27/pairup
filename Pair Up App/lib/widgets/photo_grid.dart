import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../app/constants.dart';
import '../app/strings.dart';

/// Grid of up to six profile photos with dashed "add" tiles.
///
/// Hold and drag a photo onto another to reorder; the first photo is the main one.
class PhotoGrid extends StatelessWidget {
  const PhotoGrid({
    super.key,
    required this.photos,
    required this.onAdd,
    required this.onRemove,
    required this.onMove,
    this.isUploading = false,
  });

  final List<String> photos;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  /// Called with the dragged photo's index and the index it was dropped on.
  final void Function(int from, int to) onMove;
  final bool isUploading;

  static const _columns = 3;
  static const _spacing = 10.0;

  /// Width over height of a tile; matches the 4:5 crop.
  static const _tileAspectRatio = 4 / 5;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: _columns,
      mainAxisSpacing: _spacing,
      crossAxisSpacing: _spacing,
      childAspectRatio: _tileAspectRatio,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (var i = 0; i < AppRules.maxPhotos; i++)
          if (i < photos.length)
            _PhotoTile(
              index: i,
              url: photos[i],
              onRemove: () => onRemove(i),
              onMove: onMove,
            )
          else
            _AddTile(
              // Only the first empty tile adds; it also shows upload progress.
              onTap: i == photos.length && !isUploading ? onAdd : null,
              isUploading: i == photos.length && isUploading,
            ),
      ],
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.index,
    required this.url,
    required this.onRemove,
    required this.onMove,
  });

  final int index;
  final String url;
  final VoidCallback onRemove;
  final void Function(int from, int to) onMove;

  static final _radius = BorderRadius.circular(14);

  @override
  Widget build(BuildContext context) {
    final image = ClipRRect(
      borderRadius: _radius,
      child: CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        placeholder: (_, _) => const ColoredBox(color: PairUpColors.tint),
        errorWidget: (_, _, _) => const ColoredBox(
          color: PairUpColors.tint,
          child: Icon(Icons.broken_image_outlined, color: PairUpColors.muted),
        ),
      ),
    );

    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => details.data != index,
      onAcceptWithDetails: (details) => onMove(details.data, index),
      builder: (context, candidates, _) {
        return LongPressDraggable<int>(
          data: index,
          feedback: SizedBox(width: 110, height: 138, child: Opacity(opacity: 0.85, child: image)),
          childWhenDragging: Opacity(opacity: 0.3, child: image),
          child: Stack(
            fit: StackFit.expand,
            children: [
              image,
              if (candidates.isNotEmpty)
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: _radius,
                    border: Border.all(color: PairUpColors.primary, width: 2),
                  ),
                ),
              if (index == 0)
                const Positioned(left: 6, bottom: 6, child: PairUpChip(label: Strings.mainPhoto)),
              Positioned(
                top: 4,
                right: 4,
                child: Material(
                  color: PairUpColors.ink.withValues(alpha: 0.6),
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onRemove,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: PairUpColors.onBrand,
                        semanticLabel: Strings.removePhoto,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap, required this.isUploading});

  final VoidCallback? onTap;
  final bool isUploading;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return CustomPaint(
      painter: _DashedBorderPainter(
        color: enabled || isUploading ? PairUpColors.primary : PairUpColors.line,
      ),
      child: Material(
        color: enabled || isUploading ? PairUpColors.tint.withValues(alpha: 0.4) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: isUploading
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Icon(
                    Icons.add_rounded,
                    size: 28,
                    color: enabled ? PairUpColors.primary : PairUpColors.line,
                  ),
          ),
        ),
      ),
    );
  }
}

/// Dashed rounded border of the empty photo tile.
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  static const _dash = 6.0;
  static const _gap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final border = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)));

    for (final metric in border.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += _dash + _gap) {
        canvas.drawPath(metric.extractPath(start, start + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => oldDelegate.color != color;
}
