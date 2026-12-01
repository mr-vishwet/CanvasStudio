import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:canvas_studio/canvas_studio.dart';
import '../providers/example_template_provider.dart';
import '../providers/example_audio_provider.dart';
import '../providers/example_sticker_provider.dart';
import 'brand_profile_screen.dart';
import 'export_result_screen.dart';

class EditorScreen extends StatefulWidget {
  final TemplateManifest template;
  final ExampleTemplateProvider templateProvider;
  final ExampleAudioProvider audioProvider;
  final ExampleStickerProvider stickerProvider;

  const EditorScreen({
    super.key,
    required this.template,
    required this.templateProvider,
    required this.audioProvider,
    required this.stickerProvider,
  });

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late CanvasController _controller;
  CanvasEditorConfig _config = CanvasEditorConfig.defaults;
  bool _isExporting = false;
  bool _useDarkTheme = false;

  // Library state
  List<AudioTrack> _audioTracks = [];
  AudioTrack? _selectedAudio;
  List<Sticker> _stickers = [];
  bool _librariesLoaded = false;

  @override
  void initState() {
    super.initState();
    _controller = CanvasController.empty(
      canvasSize: widget.template.canvasSize,
      type: widget.template.type == 'video'
          ? CanvasMediaType.video
          : CanvasMediaType.image,
    );
    _config = CanvasEditorConfig(
      aiAgent: null,
    );
    _controller.setAiAgent(null);
    _loadLibraries();
    _loadTemplate();
  }

  Future<void> _loadLibraries() async {
    final results = await Future.wait([
      widget.audioProvider.fetchTracks(),
      widget.stickerProvider.fetchStickers(),
    ]);
    if (mounted) {
      setState(() {
        _audioTracks = results[0] as List<AudioTrack>;
        _stickers = results[1] as List<Sticker>;
        _librariesLoaded = true;
      });
    }
  }

  Future<void> _loadTemplate() async {
    final manifest = await widget.templateProvider.fetchTemplateById(
      widget.template.id,
    );
    if (manifest == null) return;

    // Convert template layers to SDK layers
    final layers = <Layer>[];
    for (final layerJson in manifest.layers) {
      try {
        final layer = layerFromJson(layerJson);
        layers.add(layer);
      } catch (e) {
        // Skip layers that fail to parse
      }
    }

    final doc = CanvasDocument(
      id: manifest.id,
      canvasSize: manifest.canvasSize,
      type: CanvasMediaType.values.byName(manifest.type),
      layers: layers,
      updatedAt: DateTime.now(),
    );

    _controller.loadDocument(doc);
    if (manifest.defaultAudioId != null) {
      final track = _audioTracks.firstWhere(
        (t) => t.id == manifest.defaultAudioId,
        orElse: () => _audioTracks.first,
      );
      _controller.setAudio(AudioConfig(
        trackId: track.id,
        trackUrl: track.url,
        previewUrl: track.previewUrl ?? '',
        trackName: track.title,
        duration: Duration(milliseconds: track.durationMs),
      ));
      _selectedAudio = track;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleExport(ExportFormat format) async {
    if (!_config.allowedExportFormats.contains(format)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${format.name} export not available'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isExporting = true);

    try {
      final exportConfig = _controller.buildExportConfig(
        format: format,
        applyWatermark: _config.applyWatermark,
      );

      if (exportConfig.outputType == ExportOutputType.staticImage) {
        final result = await ExportRenderer.renderToBytes(
          _controller.document,
          format,
        );
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ExportResultScreen(
                imageBytes: result.bytes,
                filePath: result.suggestedFileName,
                format: format,
              ),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Video export requires FFmpeg setup'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Export failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _applyBrand() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BrandProfileScreen(
          controller: _controller,
          templateProvider: widget.templateProvider,
        ),
      ),
    );
  }

  void _toggleTheme() {
    setState(() => _useDarkTheme = !_useDarkTheme);
  }

  // ── Image: pick from gallery → add ImageLayer ────────────────────────

  Future<void> _pickAndAddImage() async {
    if (_controller.layers.length >= _config.maxLayers) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Maximum ${_config.maxLayers} layers reached')),
      );
      return;
    }
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final canvasSize = _controller.document.canvasSize;
    _controller.addLayer(ImageLayer(
      id: 'img_${DateTime.now().millisecondsSinceEpoch}',
      name: 'Image',
      position: Offset(canvasSize.width / 4, canvasSize.height / 2 - 60),
      size: Size(canvasSize.width / 2, canvasSize.height / 3),
      imageUrl: picked.path,
      localPath: picked.path,
    ));
    if (mounted) setState(() {});
  }

  // ── Stickers: bottom sheet → add StickerLayer ────────────────────────

  void _openStickerPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StickerPickerPanel(
        stickers: _stickers,
        onStickerSelected: (sticker) {
          Navigator.pop(context);
          _addStickerLayer(sticker);
        },
      ),
    );
  }

  void _addStickerLayer(Sticker sticker) {
    final canvasSize = _controller.document.canvasSize;
    _controller.addLayer(StickerLayer(
      id: 'sticker_${DateTime.now().millisecondsSinceEpoch}',
      name: sticker.name,
      position: Offset(canvasSize.width / 3, canvasSize.height / 3),
      size: Size(sticker.width.toDouble(), sticker.height.toDouble()),
      stickerId: sticker.id,
      stickerUrl: sticker.url,
    ));
    if (mounted) setState(() {});
  }

  // ── Layers: bottom sheet with LayerPanel ─────────────────────────────

  void _openLayerPanel() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        color: Theme.of(context).colorScheme.surface,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Text('Layers',
                      style: TextStyle(
                          fontSize: 18, fontWeight: ui.FontWeight.bold)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayerPanel(
                layers: _controller.layers,
                selectedId: _controller.selectedLayerId,
                onLayerSelected: (id) => _controller.selectLayer(id),
                onLayerReordered: (newIndex) {
                  final oldIndex = _controller.layers.indexWhere(
                      (l) => l.id == _controller.selectedLayerId);
                  if (oldIndex != -1) {
                    _controller.reorderLayers(oldIndex, newIndex);
                  }
                  if (mounted) setState(() {});
                },
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.visibility_off),
              title: const Text('Hide selected'),
              onTap: () {
                final id = _controller.selectedLayerId;
                if (id != null) {
                  _controller.toggleVisibility(id);
                  if (mounted) setState(() {});
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Delete selected'),
              onTap: () {
                final id = _controller.selectedLayerId;
                if (id != null) {
                  _controller.removeLayer(id);
                  if (mounted) setState(() {});
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Audio: bottom sheet with AudioPickerPanel ────────────────────────

  void _openAudioPanel() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.5,
        color: Theme.of(context).colorScheme.surface,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Text('Audio Library',
                      style: TextStyle(
                          fontSize: 18, fontWeight: ui.FontWeight.bold)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AudioPickerPanel(
                tracks: _audioTracks,
                selected: _selectedAudio,
                onTrackSelected: (track) {
                  _controller.setAudio(AudioConfig(
                    trackId: track.id,
                    trackUrl: track.url,
                    previewUrl: track.previewUrl ?? '',
                    trackName: track.title,
                    duration: Duration(milliseconds: track.durationMs),
                  ));
                  if (mounted) setState(() => _selectedAudio = track);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Brand ────────────────────────────────────────────────────────────

  void _openEffectsPlaceholder() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Effects panel — choose a filter to apply')),
    );
  }

  // ── Images library from internet (picsum.photos) ─────────────────────

  void _openImagesLibrary() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        color: Theme.of(context).colorScheme.surface,
        child: ImagesLibraryPanel(
          onImageSelected: (imageLayer) {
            Navigator.pop(context);
            _controller.addLayer(imageLayer);
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  // ── Text edit dialog ─────────────────────────────────────────────────

  void _editSelectedText() {
    final layer = _controller.selectedLayer;
    if (layer is! TextLayer) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a text layer to edit')),
      );
      return;
    }
    final textController = TextEditingController(text: layer.text);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Text'),
        content: TextField(
          controller: textController,
          maxLines: 4,
          autofocus: true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              _controller.updateTextContent(layer.id, textController.text);
              _controller.commitTextEdit(layer.id);
              Navigator.pop(context);
              if (mounted) setState(() {});
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = _useDarkTheme
        ? CanvasEditorTheme(
            primaryColor: const Color(0xFF03DAC6),
            surfaceColor: const Color(0xFF121212),
            onSurfaceColor: const Color(0xFFFFFFFF),
            borderColor: const Color(0xFF333333),
            activeColor: const Color(0xFF03DAC6),
            disabledColor: const Color(0xFF666666),
          )
        : const CanvasEditorTheme();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: _useDarkTheme
            ? const ColorScheme.dark(
                surface: Color(0xFF121212),
                onSurface: Color(0xFFFFFFFF),
              )
            : ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
        useMaterial3: true,
      ),
      home: Scaffold(
        backgroundColor: _useDarkTheme
            ? const Color(0xFF121212)
            : const Color(0xFFF5F5F5),
        body: SafeArea(
          child: Column(
            children: [
              _buildTopBar(theme),
              Expanded(
                child: CanvasEditorWidget(
                  controller: _controller,
                  config: _config,
                  canvasBackground: _useDarkTheme
                      ? const Color(0xFF1A1A2E)
                      : Colors.white,
                  onEditorReady: () {
                    debugPrint('Editor ready');
                  },
                  onExportImage: (result) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Saved to ${result.friendlyPath}'),
                        action: SnackBarAction(
                          label: 'OK',
                          onPressed: () {},
                        ),
                      ),
                    );
                  },
                  onExportError: (err) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Export failed: $err'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  },
                  onFeatureLocked: (feature) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${feature.name} requires upgrade'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  },
                  onSaveDraft: () async {
                    final json = _controller.toJson();
                    debugPrint('Draft saved: $json');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Draft saved')),
                    );
                  },
                  // Text layer double-tap → edit
                  onLayerDoubleTap: (layer) {
                    if (layer is TextLayer) _editSelectedText();
                  },
                  // Real panel / picker wiring
                  onAddImage: _pickAndAddImage,
                  onAddSticker: _openStickerPicker,
                  onOpenLayers: _openLayerPanel,
                  onOpenAudio: _openAudioPanel,
                  onOpenBrand: _applyBrand,
                  onOpenEffects: _openEffectsPlaceholder,
                  onOpenImages: _openImagesLibrary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(CanvasEditorTheme theme) {
    return Container(
      height: theme.toolbarHeight,
      color: theme.surfaceColor,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
            color: theme.onSurfaceColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              widget.template.name,
              style: TextStyle(
                color: theme.onSurfaceColor,
                fontWeight: ui.FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: Icon(Icons.undo, color: theme.onSurfaceColor),
            onPressed: _controller.canUndo ? _controller.undo : null,
            tooltip: 'Undo',
          ),
          IconButton(
            icon: Icon(Icons.redo, color: theme.onSurfaceColor),
            onPressed: _controller.canRedo ? _controller.redo : null,
            tooltip: 'Redo',
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(Icons.auto_awesome, color: theme.activeColor),
            onPressed: _applyBrand,
            tooltip: 'Brand Fill',
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(
              _useDarkTheme ? Icons.light_mode : Icons.dark_mode,
              color: theme.onSurfaceColor,
            ),
            onPressed: _toggleTheme,
            tooltip: 'Toggle Theme',
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: _isExporting ? null : () => _handleExport(ExportFormat.png),
            icon: _isExporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download, size: 18),
            label: Text(_isExporting ? 'Exporting...' : 'Export'),
            style: FilledButton.styleFrom(
              backgroundColor: theme.activeColor,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}



