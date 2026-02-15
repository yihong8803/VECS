import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:vecs/core/constants/app_images.dart';
import 'package:vecs/core/data/data_storage.dart';
import 'package:vecs/core/theme/app_colors.dart';
import 'package:vecs/core/widgets/app_image.dart';
import 'package:vecs/features/home/data/models/word_model.dart';
import 'package:vecs/features/home/data/services/word_service.dart';

class AddCardPage extends StatefulWidget {
  final String categoryId;
  final WordModel? existingWord;
  final int? wordIndex;

  const AddCardPage({
    super.key,
    required this.categoryId,
    this.existingWord,
    this.wordIndex,
  });

  @override
  State<AddCardPage> createState() => _AddCardPageState();
}

class _AddCardPageState extends State<AddCardPage> {
  Uint8List? _selectedImageBytes;
  String? _existingImagePath;
  final _nameEnController = TextEditingController();
  final _nameMsController = TextEditingController();
  String? _voiceEnPath;
  String? _voiceMsPath;
  final _imagePicker = ImagePicker();
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool? _recordingForEn;

  bool get _isEditMode => widget.existingWord != null;

  static bool _isFilePickerPath(String path) {
    if (path.startsWith('assets/') || path.startsWith('images/') || path.startsWith('sounds/')) {
      return path.contains(r'\') || (path.startsWith('/') && path.length > 10);
    }
    return path.contains(r'\') || path.startsWith('/') || path.contains(':/');
  }

  @override
  void initState() {
    super.initState();
    if (widget.existingWord != null) {
      final word = widget.existingWord!;
      _existingImagePath = word.image;
      _nameEnController.text = word.wordEn;
      _nameMsController.text = word.wordMs;
      _voiceEnPath = word.audioEn.isEmpty ? null : word.audioEn;
      _voiceMsPath = word.audioMs.isEmpty ? null : word.audioMs;
    }
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _nameEnController.dispose();
    _nameMsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
        _existingImagePath = null;
      });
    }
  }

  Future<void> _pickVoiceFile(bool isEnglish) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    String? path = file.path;
    if (path == null && file.bytes != null) {
      try {
        final ext = _extensionFromName(file.name);
        path = await DataStorage.saveAudioBytes(file.bytes!, extension: ext);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('card.could_not_save_audio'.tr(namedArgs: {'error': e.toString()})), duration: const Duration(seconds: 3)),
          );
        }
        return;
      }
    }
    if (path != null && mounted) {
      setState(() {
        if (isEnglish) {
          _voiceEnPath = path;
        } else {
          _voiceMsPath = path;
        }
      });
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('card.could_not_get_audio'.tr()), duration: const Duration(seconds: 3)),
      );
    }
  }

  static String _extensionFromName(String name) {
    final i = name.lastIndexOf('.');
    if (i >= 0 && i < name.length - 1) return name.substring(i);
    return '.mp3';
  }

  Future<void> _onRecordVoice(bool isEnglish) async {
    if (_recordingForEn != null) {
      if ((isEnglish && _recordingForEn == true) || (!isEnglish && _recordingForEn == false)) {
        await _stopRecording(isEnglish);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('card.stop_recording_first'.tr()), duration: const Duration(seconds: 3)),
          );
        }
      }
      return;
    }
    final hasPermission = await _audioRecorder.hasPermission();
    if (!hasPermission) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('card.mic_permission_required'.tr()), duration: const Duration(seconds: 3)),
        );
      }
      return;
    }
    if (!mounted) return;
    await _showCountdownThenRecord(isEnglish);
  }

  Future<void> _showCountdownThenRecord(bool isEnglish) async {
    final completer = Completer<void>();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _CountdownDialog(
        onComplete: () {
          Navigator.of(ctx).pop();
          completer.complete();
        },
      ),
    );
    await completer.future;
    if (!mounted) return;
    await _startRecording(isEnglish);
  }

  Future<void> _startRecording(bool isEnglish) async {
    try {
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/vecs_rec_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _audioRecorder.start(const RecordConfig(), path: path);
      if (mounted) {
        setState(() => _recordingForEn = isEnglish);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEnglish ? 'card.recording_english'.tr() : 'card.recording_malay'.tr(),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('card.could_not_start_recording'.tr(namedArgs: {'error': e.toString()})), duration: const Duration(seconds: 3)),
        );
      }
    }
  }

  Future<void> _stopRecording(bool isEnglish) async {
    try {
      final path = await _audioRecorder.stop();
      if (path == null || !mounted) {
        setState(() => _recordingForEn = null);
        return;
      }
      final savedPath = await DataStorage.saveAudioFile(path);
      if (mounted) {
        setState(() {
          _recordingForEn = null;
          if (isEnglish) {
            _voiceEnPath = savedPath;
          } else {
            _voiceMsPath = savedPath;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('card.recording_saved'.tr()), duration: const Duration(seconds: 3)),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _recordingForEn = null);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('card.could_not_save_recording'.tr(namedArgs: {'error': e.toString()})), duration: const Duration(seconds: 3)),
        );
      }
    }
  }

  Future<void> _onSave() async {
    final nameEn = _nameEnController.text.trim();
    final nameMs = _nameMsController.text.trim();
    if (nameEn.isEmpty && nameMs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('card.please_enter_name'.tr()), duration: const Duration(seconds: 3)),
      );
      return;
    }
    String? imagePath = _existingImagePath;
    if (_selectedImageBytes != null) {
      imagePath = await DataStorage.saveImageBytes(_selectedImageBytes!);
    }
    String? audioEnPath = _voiceEnPath;
    String? audioMsPath = _voiceMsPath;
    if (_voiceEnPath != null && _isFilePickerPath(_voiceEnPath!)) {
      try {
        audioEnPath = await DataStorage.saveAudioFile(_voiceEnPath!);
      } catch (_) {
        audioEnPath = null;
      }
    }
    if (_voiceMsPath != null && _isFilePickerPath(_voiceMsPath!)) {
      try {
        audioMsPath = await DataStorage.saveAudioFile(_voiceMsPath!);
      } catch (_) {
        audioMsPath = null;
      }
    }
    final words = await WordService.loadWords(widget.categoryId);
    final newWord = WordModel(
      image: imagePath ?? '',
      wordEn: nameEn,
      wordMs: nameMs,
      audioEn: audioEnPath ?? '',
      audioMs: audioMsPath ?? '',
    );
    if (_isEditMode && widget.wordIndex != null && widget.wordIndex! < words.length) {
      words[widget.wordIndex!] = newWord;
    } else {
      words.add(newWord);
    }
    await WordService.saveWords(widget.categoryId, words);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEditMode ? 'card.card_updated'.tr() : 'card.card_saved'.tr()), duration: const Duration(seconds: 3)),
      );
      Navigator.pop(context, true);
    }
  }

  Future<void> _onDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('card.delete_title'.tr()),
        content: Text('card.delete_content'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('common.cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('common.delete'.tr()),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final words = await WordService.loadWords(widget.categoryId);
    final idx = widget.wordIndex ?? 0;
    if (idx >= 0 && idx < words.length) {
      words.removeAt(idx);
      await WordService.saveWords(widget.categoryId, words);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('card.card_deleted'.tr()), duration: const Duration(seconds: 3)),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceWhite,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(AppImages.background, fit: BoxFit.cover),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),
                        _buildImageUploadArea(),
                        const SizedBox(height: 24),
                        _buildNameCardInput(
                          controller: _nameEnController,
                          placeholder: 'card.name_en_placeholder'.tr(),
                        ),
                        const SizedBox(height: 16),
                        _buildNameCardInput(
                          controller: _nameMsController,
                          placeholder: 'card.name_ms_placeholder'.tr(),
                        ),
                        const SizedBox(height: 24),
                        _buildVoiceInput(
                          label: 'card.voice_en_label'.tr(),
                          path: _voiceEnPath,
                          isRecording: _recordingForEn == true,
                          onRecord: () => _onRecordVoice(true),
                          onImport: () => _pickVoiceFile(true),
                        ),
                        const SizedBox(height: 16),
                        _buildVoiceInput(
                          label: 'card.voice_ms_label'.tr(),
                          path: _voiceMsPath,
                          isRecording: _recordingForEn == false,
                          onRecord: () => _onRecordVoice(false),
                          onImport: () => _pickVoiceFile(false),
                        ),
                        const SizedBox(height: 32),
                        _buildSaveButton(),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.dividerHandle,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back,
                color: AppColors.textPrimary,
                size: 24,
              ),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              _isEditMode ? 'card.edit_title'.tr() : 'card.add_title'.tr(),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          _isEditMode
              ? IconButton(
                  icon: Icon(Icons.delete_outline, color: Colors.red, size: 28),
                  onPressed: _onDelete,
                )
              : const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildImageUploadArea() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: AppColors.dividerHandle.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderMedium),
        ),
        child: _selectedImageBytes != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.memory(
                  _selectedImageBytes!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              )
            : _existingImagePath != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AppImage(
                      path: _existingImagePath!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 200,
                    ),
                  )
                : Center(
                    child: Icon(Icons.add, size: 64, color: AppColors.textPrimary),
                  ),
      ),
    );
  }

  Widget _buildNameCardInput({
    required TextEditingController controller,
    required String placeholder,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 16),
          prefixIcon: Icon(Icons.edit, color: AppColors.iconMuted, size: 22),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceInput({
    required String label,
    required String? path,
    required bool isRecording,
    required VoidCallback onRecord,
    required VoidCallback onImport,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isRecording ? 'card.recording_in_progress'.tr() : (path ?? label),
              style: TextStyle(
                fontSize: path != null || isRecording ? 14 : 16,
                color: path != null || isRecording
                    ? AppColors.textPrimary
                    : AppColors.textMuted,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton(
                  onPressed: onRecord,
                  icon: Icon(
                    Icons.mic,
                    color: isRecording ? Colors.red : AppColors.iconMuted,
                    size: 24,
                  ),
                  tooltip: isRecording ? 'card.recording_stop'.tr() : 'card.record'.tr(),
                ),
                IconButton(
                  onPressed: isRecording ? () {} : onImport,
                  icon: Icon(
                    Icons.upload_file,
                    color: AppColors.iconMuted,
                    size: 24,
                  ),
                  tooltip: 'card.import_audio'.tr(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: _onSave,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.button,
          foregroundColor: AppColors.textSecondary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          'card.save'.tr(),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _CountdownDialog extends StatefulWidget {
  final VoidCallback onComplete;

  const _CountdownDialog({required this.onComplete});

  @override
  State<_CountdownDialog> createState() => _CountdownDialogState();
}

class _CountdownDialogState extends State<_CountdownDialog> {
  int _count = 3;

  @override
  void initState() {
    super.initState();
    _runCountdown();
  }

  Future<void> _runCountdown() async {
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _count = 2);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _count = 1);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Text(
        '$_count',
        style: const TextStyle(fontSize: 72, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
    );
  }
}
