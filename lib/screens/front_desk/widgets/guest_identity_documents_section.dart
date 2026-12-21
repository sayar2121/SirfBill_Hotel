import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

const List<String> guestIdTypeOptions = [
  'Aadhaar',
  'PAN',
  'Passport',
  'Driving License',
  'Voter ID',
  'Other',
];

class PendingGuestDoc {
  String idType;
  String idNumber;
  String customDetails;
  Uint8List? bytes;
  String fileName;

  PendingGuestDoc({
    this.idType = 'Aadhaar',
    this.idNumber = '',
    this.customDetails = '',
    this.bytes,
    this.fileName = '',
  });
}

class GuestIdentityDocumentsSection extends StatelessWidget {
  final List<PendingGuestDoc> rows;
  final VoidCallback onChanged;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final String title;
  final bool uploading;
  final VoidCallback? onUploadBatch;

  const GuestIdentityDocumentsSection({
    super.key,
    required this.rows,
    required this.onChanged,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    this.title = 'Identity Documents',
    this.uploading = false,
    this.onUploadBatch,
  });

  Future<void> _pickFile(BuildContext context, PendingGuestDoc row) async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'tiff', 'tif', 'webp'],
      withData: true,
    );
    if (res == null || res.files.isEmpty) return;
    final file = res.files.first;
    if (file.bytes == null) return;
    if (file.bytes!.length > 10 * 1024 * 1024) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(backgroundColor: Color(0xFFDC2626), content: Text('File exceeds 10 MB limit.')),
        );
      }
      return;
    }
    row.bytes = file.bytes;
    row.fileName = file.name;
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final attachedCount = rows.where((r) => r.bytes != null).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textPrimary)),
            ),
            TextButton.icon(
              onPressed: () {
                rows.add(PendingGuestDoc());
                onChanged();
              },
              icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
              label: const Text('+ Add Document', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        if (rows.isEmpty)
          Text(
            'No documents queued. Click "+ Add Document" to attach Aadhaar, PAN, Passport, etc.',
            style: TextStyle(fontSize: 12, color: textSecondary),
          )
        else
          ...List.generate(rows.length, (i) {
            final row = rows[i];
            return Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Document #${i + 1}', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: textSecondary)),
                      ),
                      IconButton(
                        tooltip: 'Remove row',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          rows.removeAt(i);
                          onChanged();
                        },
                        icon: const Icon(Icons.close_rounded, size: 18, color: Color(0xFFDC2626)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 155,
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: guestIdTypeOptions.contains(row.idType) ? row.idType : 'Other',
                          decoration: InputDecoration(
                            labelText: 'ID Type',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                          ),
                          items: guestIdTypeOptions.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 12.5)))).toList(),
                          onChanged: (v) {
                            if (v != null) {
                              row.idType = v;
                              onChanged();
                            }
                          },
                        ),
                      ),
                      SizedBox(
                        width: 165,
                        child: TextFormField(
                          initialValue: row.idNumber,
                          onChanged: (v) => row.idNumber = v,
                          decoration: InputDecoration(
                            labelText: 'ID Number (optional)',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 210,
                        child: TextFormField(
                          initialValue: row.customDetails,
                          onChanged: (v) => row.customDetails = v,
                          decoration: InputDecoration(
                            labelText: 'Custom Details / Notes',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _pickFile(context, row),
                        icon: Icon(row.bytes != null ? Icons.check_circle_rounded : Icons.upload_file_rounded, size: 16),
                        label: Text(
                          row.fileName.isNotEmpty ? row.fileName : 'Choose File',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        if (onUploadBatch != null && attachedCount > 0) ...[
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: uploading ? null : onUploadBatch,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F766E), foregroundColor: Colors.white),
            icon: const Icon(Icons.cloud_upload_outlined, size: 16),
            label: Text(uploading ? 'Uploading...' : 'Upload $attachedCount Document(s)'),
          ),
        ],
      ],
    );
  }
}
