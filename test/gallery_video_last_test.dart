import 'package:aasyou/screens/product_detail_page/widgets/image_slider_page.dart';
import 'package:aasyou/screens/product_detail_page/widgets/product_video_player.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view/photo_view.dart';

/// Client 2026-11-19 ("Video upload kiya hai direct video play ho rha ...
/// Pahale Image dikhani chahiye right side karne par last me video aana
/// chahiye"): the gallery opened on the video and played it before any photo.
/// Photos now come first and the video is the last page.
void main() {
  testWidgets('the full-screen gallery opens on a photo and keeps the video for the last page', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: ImageSliderPage(
        images: ['https://example.test/a.jpg', 'https://example.test/b.jpg'],
        videoUrl: 'https://example.test/v.mp4',
        initialIndex: 0,
      ),
    ));
    await tester.pump();

    expect(find.byType(PhotoView), findsOneWidget, reason: 'page 0 is a photo');
    expect(find.byType(ProductVideoPlayer), findsNothing, reason: 'no video on the first page');

    // The VIDEO badge is on the last thumbnail, right of the photo thumbnails.
    final video = tester.getCenter(find.text('VIDEO'));
    final thumbs = find.byIcon(Icons.play_circle_outline);
    expect(thumbs, findsOneWidget);
    final firstThumbLeft = tester.getTopLeft(find.byType(AnimatedContainer).first).dx;
    expect(video.dx, greaterThan(firstThumbLeft + 200), reason: 'video thumbnail comes after both photos');
  });
}
