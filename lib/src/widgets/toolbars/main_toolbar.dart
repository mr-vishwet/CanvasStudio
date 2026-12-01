import 'package:canvas_studio/canvas_studio.dart';
import 'package:flutter/material.dart';
import '../../models/export/export_config.dart';
import '../../state/canvas_controller.dart';
import '../canvas_editor_config.dart';

class MainToolbar extends StatelessWidget {
  final CanvasController controller;
  final CanvasEditorConfig config;
  final void Function(ExportFormat) onExport;
  final void Function(EditorFeature)? onFeatureLocked;

  /// Host-app callbacks so real panels/pickers open instead of placeholders.
  final VoidCallback? onAddText;
  final VoidCallback? onAddImage;
  final VoidCallback? onAddSticker;
  final VoidCallback? onOpenLayers;
  final VoidCallback? onOpenAudio;
  final VoidCallback? onOpenBrand;
  final VoidCallback? onOpenEffects;
  final VoidCallback? onOpenImages;

  const MainToolbar({
    super.key,
    required this.controller,
    required this.config,
    required this.onExport,
    this.onFeatureLocked,
    this.onAddText,
    this.onAddImage,
    this.onAddSticker,
    this.onOpenLayers,
    this.onOpenAudio,
    this.onOpenBrand,
    this.onOpenEffects,
    this.onOpenImages,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 0.5,
          ),
        ),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          _ToolbarItem(
            icon: Icons.text_fields,
            label: 'Text',
            onTap: () => _onTapText(context),
          ),
          _ToolbarItem(
            icon: Icons.image_outlined,
            label: 'Image',
            onTap: () => _onTapImage(context),
          ),
          _ToolbarItem(
            icon: Icons.photo_library,
            label: 'Images',
            onTap: () => _onTapImages(context),
          ),
          _ToolbarItem(
            icon: Icons.auto_awesome,
            label: 'Stickers',
            onTap: () => _checkFeature(context, EditorFeature.stickers, () => _onTapSticker(context)),
          ),
          _ToolbarItem(
            icon: Icons.format_shapes_outlined,
            label: 'Shapes',
            onTap: () => _checkFeature(context, EditorFeature.shapes, () => _onTapShapes(context)),
          ),
          _ToolbarItem(
            icon: Icons.tune,
            label: 'Effects',
            onTap: () => _checkFeature(context, EditorFeature.effects, () => _onTapEffects(context)),
          ),
          _ToolbarItem(
            icon: Icons.music_note_outlined,
            label: 'Audio',
            onTap: () => _checkFeature(context, EditorFeature.unlimitedAudio, () => _onTapAudio(context)),
          ),
          if (config.enableLayerPanel)
            _ToolbarItem(
              icon: Icons.layers_outlined,
              label: 'Layers',
              onTap: () => _onTapLayers(context),
            ),
          if (config.enableBrandFill)
            _ToolbarItem(
              icon: Icons.business_outlined,
              label: 'Brand',
              onTap: () => _checkFeature(context, EditorFeature.brandFill, () => _onTapBrand(context)),
            ),
          if (config.isFeatureEnabled(EditorFeature.aiMode))
            _ToolbarItem(
              icon: Icons.auto_awesome_outlined,
              label: 'AI',
              onTap: () => _runAiTask(context),
            ),
          _ToolbarItem(
            icon: Icons.photo_size_select_large_outlined,
            label: 'Export MP4',
            onTap: () => _checkFeature(
              context,
              EditorFeature.videoExport,
                  () => onExport(ExportFormat.mp4),
            ),
          ),
        ],
      ),
    );
  }

  void _checkFeature(
      BuildContext context,
      EditorFeature feature,
      VoidCallback onAllowed,
      ) {
    if (!config.isFeatureEnabled(feature)) {
      onFeatureLocked?.call(feature);
      return;
    }
    onAllowed();
  }

  void _runAiTask(BuildContext context) {
    final agent = config.aiAgent;
    if (agent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connect an AI agent to use AI mode')),
      );
      return;
    }
    agent.performTask('Improve the selected layer');
  }

  void _onTapImages(BuildContext context) {
    onOpenImages ?? () {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Images library not wired by host app')),
      );
    }();
  }

  void _onTapText(BuildContext context) {
    if (controller.layers.length >= config.maxLayers) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Maximum ${config.maxLayers} layers reached')),
      );
      return;
    }
    onAddText ?? () {
      // Default: add a TextLayer at canvas center
      final canvasSize = controller.document.canvasSize;
      controller.addLayer(TextLayer(
        id: 'text_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Text',
        position: Offset(canvasSize.width / 4, canvasSize.height / 2 - 30),
        size: Size(canvasSize.width / 2, 60),
        text: 'Tap to edit',
        fontFamily: 'Roboto',
        fontSize: 32,
      ));
    }();
  }

  void _onTapImage(BuildContext context) {
    onAddImage ?? () {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image picker not wired by host app')),
      );
    }();
  }

  void _onTapSticker(BuildContext context) {
    onAddSticker ?? () {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sticker picker not wired by host app')),
      );
    }();
  }

  void _onTapShapes(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Shapes — pick a shape to add')),
    );
  }

  void _onTapEffects(BuildContext context) {
    onOpenEffects ?? () {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Effects panel not wired by host app')),
      );
    }();
  }

  void _onTapAudio(BuildContext context) {
    onOpenAudio ?? () {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Audio library not wired by host app')),
      );
    }();
  }

  void _onTapLayers(BuildContext context) {
    onOpenLayers ?? () {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Layer panel not wired by host app')),
      );
    }();
  }

  void _onTapBrand(BuildContext context) {
    onOpenBrand ?? () {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Brand panel not wired by host app')),
      );
    }();
  }
}

class _ToolbarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;

  const _ToolbarItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 64,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 10, color: color),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
