import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

enum RecState { idle, recording, recorded, permissionDenied }

/// Record, replay and compare. No accent scoring.
class PronunciationController extends ChangeNotifier {
  final _recorder = AudioRecorder();
  final _player = AudioPlayer();
  RecState state = RecState.idle;
  String? path;

  Future<void> start() async {
    if (!await _recorder.hasPermission()) {
      state = RecState.permissionDenied;
      notifyListeners();
      return;
    }
    final dir = await getApplicationDocumentsDirectory();
    path = p.join(dir.path, 'rec_${DateTime.now().millisecondsSinceEpoch}.m4a');
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path!);
    state = RecState.recording;
    notifyListeners();
  }

  Future<void> stop() async {
    path = await _recorder.stop();
    state = path == null ? RecState.idle : RecState.recorded;
    notifyListeners();
  }

  Future<void> playMine() async {
    if (path == null) return;
    await _player.setFilePath(path!);
    await _player.play();
  }

  /// Original audio: a bundled asset or a downloaded file.
  Future<void> playOriginalAsset(String assetPath) async {
    await _player.setAsset(assetPath);
    await _player.play();
  }

  @override
  void dispose() {
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }
}
