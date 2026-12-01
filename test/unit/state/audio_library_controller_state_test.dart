import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:canvas_studio/canvas_studio.dart';

class _FakeAudioProvider implements AudioProvider {
  _FakeAudioProvider({this.tracks = const []});

  final List<AudioTrack> tracks;
  Completer<void>? gate;

  @override
  Future<List<AudioTrack>> fetchTracks({String? festival, int page = 1}) async {
    if (gate != null) await gate!.future;
    return tracks;
  }

  @override
  Future<List<String>> fetchCategories() async => [];

  @override
  Future<List<AudioTrack>> fetchUserUploads() async => tracks;

  @override
  Future<AudioTrack> uploadAudio(String localFilePath) async => tracks.first;

  @override
  bool canAccessTrack(AudioTrack track) => true;
}

const _track = AudioTrack(
  id: 'at_1',
  title: 'Track 1',
  artist: 'Artist 1',
  url: 'https://cdn.example.com/t1.mp3',
  durationMs: 180000,
);

void main() {
  group('AudioLibraryController (state)', () {
    test('initializes with empty tracks', () {
      final controller = AudioLibraryController(_FakeAudioProvider());
      expect(controller.tracks, isEmpty);
      expect(controller.isLoading, false);
      expect(controller.selected, null);
    });

    test('loadTracks populates tracks from provider', () async {
      final controller = AudioLibraryController(
        _FakeAudioProvider(tracks: const [_track]),
      );

      await controller.loadTracks();

      expect(controller.tracks, hasLength(1));
      expect(controller.tracks.first.title, 'Track 1');
    });

    test('loadTracks sets isLoading while fetching and clears it after',
        () async {
      final provider = _FakeAudioProvider(tracks: const [_track]);
      provider.gate = Completer<void>();
      final controller = AudioLibraryController(provider);

      final future = controller.loadTracks();
      expect(controller.isLoading, true);

      provider.gate!.complete();
      await future;
      expect(controller.isLoading, false);
    });

    test('selectTrack updates selected and clearSelection resets it', () {
      final controller = AudioLibraryController(_FakeAudioProvider());

      const track = AudioTrack(
        id: 'at_1',
        title: 'Track 1',
        artist: 'Artist 1',
        url: 'https://cdn.example.com/t1.mp3',
        durationMs: 180000,
      );
      controller.selectTrack(track);
      expect(controller.selected, track);

      controller.clearSelection();
      expect(controller.selected, null);
    });

    test('selectedAsConfig returns null when no track selected', () {
      final controller = AudioLibraryController(_FakeAudioProvider());
      expect(controller.selectedAsConfig(), null);
    });

    test('selectedAsConfig returns AudioConfig when track selected', () {
      final controller = AudioLibraryController(_FakeAudioProvider());
      const track = AudioTrack(
        id: 'at_1',
        title: 'Track 1',
        artist: 'Artist 1',
        url: 'https://cdn.example.com/t1.mp3',
        previewUrl: 'https://cdn.example.com/t1_preview.mp3',
        durationMs: 180000,
        festival: 'diwali',
      );
      controller.selectTrack(track);

      final config = controller.selectedAsConfig();
      expect(config, isNotNull);
      expect(config!.trackId, 'at_1');
      expect(config.trackUrl, 'https://cdn.example.com/t1.mp3');
      expect(config.previewUrl, 'https://cdn.example.com/t1_preview.mp3');
      expect(config.trackName, 'Track 1');
      expect(config.duration, const Duration(milliseconds: 180000));
      expect(config.festival, 'diwali');
    });

    test('loadUserUploads populates tracks', () async {
      final controller = AudioLibraryController(
        _FakeAudioProvider(tracks: const [_track]),
      );
      await controller.loadUserUploads();
      expect(controller.tracks, hasLength(1));
    });
  });
}
