import 'package:flutter/material.dart';
import '../../models/layer/image_layer.dart';

/// Panel showing stock images from the internet (Lorem Picsum) that the user
/// can add to the canvas as ImageLayers.
class ImagesLibraryPanel extends StatefulWidget {
  final ValueChanged<ImageLayer> onImageSelected;
  final int imageCount;

  const ImagesLibraryPanel({
    super.key,
    required this.onImageSelected,
    this.imageCount = 24,
  });

  @override
  State<ImagesLibraryPanel> createState() => _ImagesLibraryPanelState();
}

class _ImagesLibraryPanelState extends State<ImagesLibraryPanel> {
  final ScrollController _scrollController = ScrollController();
  int _nextPage = 1;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Images Library',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: GridView.builder(
            controller: _scrollController,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: widget.imageCount,
            itemBuilder: (context, index) {
              final seed = 'img_${index + 1}';
              final url =
                  'https://picsum.photos/seed/$seed/300/300';
              return GestureDetector(
                onTap: () {
                  widget.onImageSelected(ImageLayer(
                    id: 'img_${DateTime.now().millisecondsSinceEpoch}',
                    name: 'Stock Image $seed',
                    position: const Offset(0, 0),
                    size: const Size(200, 200),
                    imageUrl: url,
                    localPath: url,
                  ));
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.image_not_supported),
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: Colors.grey[200],
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
