import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'screenshot_picker_stub.dart'
    if (dart.library.js_interop) 'screenshot_picker_web.dart';

/// Opens a browser image picker and returns `{name, dataUrl}` (or null if canceled).
Future<({String name, String dataUrl})?> pickTransactionScreenshot() =>
    pickTransactionScreenshotImpl();

/// Decodes a `data:image/...;base64,...` string (or plain base64) into bytes.
Uint8List? decodeScreenshotBytes(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final trimmed = raw.trim();
  final base64Part = trimmed.startsWith('data:')
      ? (trimmed.contains(',') ? trimmed.substring(trimmed.indexOf(',') + 1) : '')
      : trimmed;
  if (base64Part.isEmpty) return null;
  try {
    return base64Decode(base64Part);
  } catch (_) {
    return null;
  }
}

/// Reusable Upload Transaction Screenshot field with thumbnail preview & viewer.
class TransactionScreenshotField extends StatelessWidget {
  const TransactionScreenshotField({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.requiredField = true,
    this.errorText,
    this.fileName,
  });

  final String? value;
  final ValueChanged<({String? dataUrl, String? fileName})> onChanged;
  final bool enabled;
  final bool requiredField;
  final String? errorText;
  final String? fileName;

  @override
  Widget build(BuildContext context) {
    final bytes = decodeScreenshotBytes(value);
    final hasImage = bytes != null && bytes.isNotEmpty;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          requiredField
              ? 'Transaction Screenshot *'
              : 'Transaction Screenshot',
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: errorText != null
                  ? theme.colorScheme.error
                  : theme.colorScheme.outlineVariant,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: !enabled
                        ? null
                        : () async {
                            try {
                              final picked = await pickTransactionScreenshot();
                              if (picked != null) {
                                onChanged((
                                  dataUrl: picked.dataUrl,
                                  fileName: picked.name,
                                ));
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      e.toString().replaceFirst(
                                        'Bad state: ',
                                        '',
                                      ),
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                    icon: const Icon(Icons.upload_file_outlined, size: 18),
                    label: Text(
                      hasImage
                          ? 'Replace Screenshot'
                          : 'Upload Transaction Screenshot',
                    ),
                  ),
                  if (hasImage)
                    TextButton.icon(
                      onPressed: () =>
                          showScreenshotPreviewDialog(context, value!),
                      icon: const Icon(Icons.visibility_outlined, size: 16),
                      label: Text(
                        fileName == null || fileName!.isEmpty
                            ? 'Preview (${(bytes.lengthInBytes / 1024).ceil()} KB)'
                            : '$fileName (${(bytes.lengthInBytes / 1024).ceil()} KB)',
                      ),
                    ),
                  if (hasImage && enabled)
                    IconButton(
                      tooltip: 'Remove screenshot',
                      onPressed: () =>
                          onChanged((dataUrl: null, fileName: null)),
                      icon: const Icon(Icons.close, size: 18),
                    ),
                ],
              ),
              if (hasImage) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.memory(
                    bytes,
                    height: 96,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText!,
            style: TextStyle(fontSize: 12, color: theme.colorScheme.error),
          ),
        ],
      ],
    );
  }
}

Future<void> showScreenshotPreviewDialog(
  BuildContext context,
  String rawDataUrl,
) async {
  final bytes = decodeScreenshotBytes(rawDataUrl);
  if (bytes == null) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Transaction Screenshot'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 520),
        child: InteractiveViewer(
          child: Image.memory(bytes, fit: BoxFit.contain),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
