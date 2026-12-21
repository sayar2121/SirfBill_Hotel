import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

class BuildingImagePicker extends StatelessWidget {
  final Uint8List? profileBytes;
  final String? profileName;
  final List<(String name, Uint8List bytes)> galleryImages;
  final void Function(String name, Uint8List bytes) onPickProfile;
  final void Function(List<(String name, Uint8List bytes)> added) onAddGallery;
  final void Function(int index) onRemoveGallery;

  const BuildingImagePicker({
    super.key,
    required this.profileBytes,
    required this.profileName,
    required this.galleryImages,
    required this.onPickProfile,
    required this.onAddGallery,
    required this.onRemoveGallery,
  });

  Future<void> _pickProfile() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
    if (res != null && res.files.single.bytes != null) {
      onPickProfile(res.files.single.name, res.files.single.bytes!);
    }
  }

  Future<void> _pickGallery() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.image, allowMultiple: true, withData: true);
    if (res != null) {
      final list = <(String, Uint8List)>[];
      for (final f in res.files) {
        if (f.bytes != null) list.add((f.name, f.bytes!));
      }
      if (list.isNotEmpty) onAddGallery(list);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final subBg = isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: subBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Building Photos', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: profileBytes != null
                    ? Image.memory(profileBytes!, width: 56, height: 56, fit: BoxFit.cover)
                    : Container(
                        width: 56,
                        height: 56,
                        color: const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                        child: const Icon(Icons.apartment_rounded, color: Color(0xFF1D4ED8)),
                      ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 110, maxWidth: 220),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Profile Picture', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                    Text(profileName ?? 'No file selected', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: _pickProfile,
                icon: const Icon(Icons.upload_rounded, size: 15),
                label: const Text('Upload Profile', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Gallery Photos (${galleryImages.length})', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                TextButton.icon(
                  onPressed: _pickGallery,
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 16),
                  label: const Text('Add Multiple Photos', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
          if (galleryImages.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(galleryImages.length, (i) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(galleryImages[i].$2, width: 64, height: 64, fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: InkWell(
                        onTap: () => onRemoveGallery(i),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                          child: const Icon(Icons.close, size: 12, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ],
      ),
    );
  }
}
