# 🎨 canvas_studio

> A lightweight, general-purpose Flutter SDK for building image & video editing canvas experiences — **offline-first, on-device, pub.dev ready**.

---

## 📸 What You'll Build

When the SDK is complete, your host app will look and feel like this:

![Canvas Studio Hero — Canvas Editor UI](example/assets/screenshots/hero-canvas.png)

### 🎯 End-to-End Flow

```
Template Picker  →  Canvas Editor  →  Brand Auto-Fill  →  Export  →  Share
     │                  │                 │             │          │
     ▼                  ▼                 ▼             ▼          ▼
  [Grid of          [CustomPainter     [business_name   [PNG/JPG   [WhatsApp,
   templates]         canvas +          Sharma           MP4]       Instagram]
   5 starter          RepaintBoundary   Electronics]      (on-device)
   templates]         layers)
```

---

## 💡 The Idea

**One canvas for image and video.** Pick a template or start blank, layer text, image, shape, sticker and paint, add music, auto-fill your brand, export PNG / JPG / MP4 up to 4K — on-device, offline-first.

| Home | Editor | Text |
| --- | --- | --- |
| <img src="docs/reference/01-home.jpg" width="270" alt="Home"> | <img src="docs/reference/02-canvas-editor-layers.jpg" width="270" alt="Canvas editor"> | <img src="docs/reference/03-text-styling-font.jpg" width="270" alt="Text styling"> |
| Music | Templates | Brand |
| <img src="docs/reference/04-add-music-video.jpg" width="270" alt="Add music"> | <img src="docs/reference/05-templates.jpg" width="270" alt="Templates"> | <img src="docs/reference/06-brand-auto-fill.jpg" width="270" alt="Brand Auto-Fill"> |
| Export | Demo: pill | Demo: ribbon |
| <img src="docs/reference/07-export-project.jpg" width="270" alt="Export"> | <img src="docs/reference/08-demo-badge-pill.jpg" width="270" alt="Demo badge, pill"> | <img src="docs/reference/09-demo-badge-ribbon.jpg" width="270" alt="Demo badge, ribbon"> |
| Demo: splash | | |
| <img src="docs/reference/10-demo-badge-splash.jpg" width="270" alt="Demo badge, splash"> |

Screens 8–10 are the same Home screen — three "DEMO APP" options. Pick one.

Names and numbers in the screens are placeholder demo content.

---

## ✨ Features

| Feature | Description | Status | Preview |
|---------|-------------|--------|---------|
| 🖼️ **Layered Canvas** | Text, Image, Shape, Sticker, Paint layers with z-order | ✅ Done | |
| 🎬 **Video Export** | Image + audio → MP4 via on-device FFmpeg | ✅ Done | ![Video Export](example/assets/screenshots/feature-video.png) |
| 🏷️ **Brand Auto-Fill** | PlaceholderName matching + logo injection | ✅ Done | |
| 🧹 **BG Removal** | On-device ONNX U2Net (no API cost) | ✅ Done | ![Image Editing](example/assets/screenshots/feature-image.png) |
| 🌐 **Indic Scripts** | Devanagari, Bengali, Tamil, Telugu, Gujarati | ✅ Done | ![Text Editing](example/assets/screenshots/feature-text.png) |
| 🎨 **Full Customization** | Theme, icons, fonts, toolbar, hooks | ✅ Done | |
| 📦 **Template System** | Pluggable `TemplateProvider` interface | ✅ Done | |
| 🎵 **Audio Library** | Pluggable `AudioProvider` with preview | ✅ Done | |
| ↩️ **Undo/Redo** | 50-step immutable snapshot stack | ✅ Done | |
| 📐 **Snap Lines** | Center + edge alignment guides | ✅ Done | |
| 📱 **Offline-First** | 91% of features work without internet | ✅ Done | |

---

## 🏗️ Architecture

![SDK Architecture Diagram](docs/assets/architecture.png)

### Layer Types

| Layer | Icon | Use Case |
|-------|------|----------|
| `TextLayer` | 📝 | Titles, descriptions, Indic script text |
| `ImageLayer` | 🖼️ | Product photos, backgrounds, logos |
| `ShapeLayer` | 🔲 | Rectangles, circles, lines, polygons |
| `StickerLayer` | ✨ | Emoji, festival elements, decorative |
| `PaintLayer` | 🖌️ | Freehand drawing, signatures |

---

## 📱 Platform Support

![Platform Support Matrix](docs/assets/platform-support.png)

---

## 🚀 Quick Start

### 1. Add to `pubspec.yaml`

```yaml
dependencies:
  canvas_studio: ^0.1.0
  # Optional: for background removal
  image_background_remover: ^2.0.0
  # Optional: for video export
  ffmpeg_kit_flutter_new: ^4.1.0
```

### 2. Basic Usage

```dart
import 'package:canvas_studio/canvas_studio.dart';
import 'dart:typed_data';

class MyEditorScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = CanvasController.empty(
      canvasSize: const Size(1080, 1080),
      type: CanvasMediaType.image,
    );

    // Add a title layer
    controller.addLayer(TextLayer(
      id: 'title',
      name: 'Title',
      position: const Offset(80, 400),
      size: const Size(920, 120),
      text: 'Canvas Studio',
      fontFamily: 'Roboto',
      fontSize: 72,
      color: const Color(0xFFFFFFFF),
    ));

    // Add an image layer
    controller.addLayer(ImageLayer(
      id: 'product',
      name: 'Product Image',
      position: const Offset(200, 200),
      size: const Size(400, 400),
      imageUrl: 'https://cdn.example.com/product.jpg',
    ));

    return CanvasEditorWidget(
      controller: controller,
      config: CanvasEditorConfig.defaults,
      canvasBackground: const Color(0xFF1A1A2E),
      onExportImage: (result) async {
        // result.bytes — Uint8List PNG/JPG
        // result.suggestedFileName — filename
        await saveToGallery(result.bytes);
      },
      onSaveDraft: (doc) async {
        await saveDraftToHive(doc.toJson());
      },
      onFeatureLocked: (feature) {
        showUpgradeDialog(feature);
      },
    );
  }
}
```

### 3. Load a Template

```dart
final template = await templateProvider.fetchTemplateById('tpl_business_card');
final doc = CanvasDocument(
  id: template.id,
  canvasSize: template.canvasSize,
  type: CanvasMediaType.image,
  layers: template.layers.map((l) => layerFromJson(l)).toList(),
  updatedAt: DateTime.now(),
);
controller.loadDocument(doc);
```

### 4. Apply Brand Info

```dart
controller.applyBrandProfile(BrandProfile(
  businessName: 'Sharma Electronics',
  phone: '+91 98765 43210',
  address: 'Mumbai, India',
  tagline: 'Quality Products Since 1990',
  logoUrl: 'https://cdn.example.com/logo.png',
));
// All layers with placeholderName='business_name' get auto-filled
// Text auto-shrinks to fit layer bounds
// Single undo step for the entire operation
```

### 5. Export

```dart
// PNG export
final config = controller.buildExportConfig(
  format: ExportFormat.png,
  applyWatermark: true,
);
final result = await ExportRenderer.renderToBytes(
  controller.document,
  config.format,
);
// result.bytes → Uint8List
// result.suggestedFileName → 'canvas_export_1234567890.png'

// MP4 export (image + audio)
controller.setAudio(AudioConfig(
  trackId: 'audio_01',
  trackUrl: 'https://cdn.example.com/track.mp3',
  previewUrl: 'https://cdn.example.com/preview.mp3',
  trackName: 'Diwali Beat',
  duration: Duration(minutes: 3),
));
final videoConfig = controller.buildExportConfig(
  format: ExportFormat.mp4,
);
// FFmpeg command built on-device, no backend needed
```

---

## 📱 Example App

The `example/` directory contains a complete host app demonstrating every feature:

```
example/lib/
├── main.dart                    # App entry + TemplatePickerScreen route
├── screens/
│   ├── template_picker_screen.dart  # Template grid with category filters
│   ├── editor_screen.dart           # Full CanvasEditorWidget integration
│   ├── brand_profile_screen.dart    # Brand info form + logo picker
│   └── export_result_screen.dart    # Export preview + share
└── providers/
    ├── example_template_provider.dart   # 5 starter templates
    ├── example_audio_provider.dart      # 4 tracks with festival categories
    └── example_sticker_provider.dart    # 5 stickers across 3 categories
```

Run it:

```bash
cd example
flutter pub get
flutter run
```

---

## 🛠️ Provider Interfaces (Host App Implements)

```dart
abstract class TemplateProvider {
  Future<List<TemplateManifest>> fetchTemplates({
    String? category,
    TemplateAspectRatio? ratio,
    int page = 1,
  });
  Future<TemplateManifest?> fetchTemplateById(String id);
}

abstract class AudioProvider {
  Future<List<AudioTrack>> fetchTracks({String? festival, int page = 1});
  Future<List<String>> fetchCategories();
  Future<List<AudioTrack>> fetchUserUploads();
  Future<AudioTrack> uploadAudio(String localFilePath);
  bool canAccessTrack(AudioTrack track);
}

abstract class StickerProvider {
  Future<List<StickerCategory>> fetchCategories();
  Future<List<Sticker>> fetchStickers({String? categoryId, int page = 1});
}
```

---

## 🎨 Developer Customization

| Customization | How |
|---------------|-----|
| **Theme** | `CanvasEditorTheme` (ThemeExtension) — colors, borders, radii |
| **Icons** | `CanvasEditorIcons` — override any icon with one line |
| **Fonts** | `CanvasFontConfig` — Google + asset + network + per-script Indic |
| **Toolbar** | `CanvasToolbarConfig` — custom tools, layout, labels |
| **Slots** | `SlotOverrides` — 8 builder slots for custom UI |
| **Hooks** | `onExportImage`, `onSaveDraft`, `onFeatureLocked`, `onLayerSelected` |
| **Feature Gates** | `isFeatureEnabled(EditorFeature)` + `onFeatureLocked` callback |
| **Localization** | `CanvasEditorLocalizations` — EN, HI, MR, BN presets |

---

## 📦 Size & Performance

| Metric | Target |
|--------|--------|
| Core SDK APK size | < 5 MB |
| With ONNX BG removal | +25-30 MB (optional) |
| With FFmpeg video | +15-30 MB (optional) |
| PNG export time | < 500ms (1080×1080) |
| Canvas FPS (10 layers) | 60 fps |
| Undo/redo steps | 50 |
| Offline capability | 91% of features |

---

## 📋 Roadmap

```mermaid
gantt
    title canvas_studio Development Roadmap
    dateFormat  YYYY-MM-DD
    section Phase 1
    Core Canvas Engine       :done, p1, 2026-03-01, 3w
    Image + Text Tools       :done, p2, 2026-03-22, 2w
    section Phase 3
    Templates + Brand Auto-Fill :done, p3, 2026-04-05, 1w
    section Phase 4
    Audio + Video Export     :done, p4, 2026-04-12, 2w
    section Phase 5
    Developer Customization  :active, p5, 2026-04-26, 2w
    Example App + Publish    :p6, 2026-05-10, 2w
```

---

## 📄 License

MIT License — see [LICENSE](LICENSE) for details.

---

## 🤝 Contributing

1. Fork the repo
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'feat: add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

**Built with Flutter • Published on pub.dev • MIT Licensed**
