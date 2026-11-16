import 'package:flutter/material.dart';
import 'package:humo_kids/core/api/api_client.dart';
import 'package:humo_kids/core/api/api_config.dart';
import 'package:humo_kids/core/constants/app_colors.dart';

/// Python backend URL manzilini ilova ichidan sozlash dialogi
class BackendConfigDialog extends StatefulWidget {
  const BackendConfigDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => const BackendConfigDialog(),
    );
  }

  @override
  State<BackendConfigDialog> createState() => _BackendConfigDialogState();
}

class _BackendConfigDialogState extends State<BackendConfigDialog> {
  late final TextEditingController _urlController;
  bool _isTesting = false;
  String? _testResult;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: ApiConfig.baseUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    setState(() {
      _isTesting = true;
      _testResult = null;
    });

    try {
      ApiConfig.setBaseUrl(url);
      final data = await ApiClient.instance.get('/health');
      if (mounted) {
        setState(() {
          _isSuccess = true;
          _testResult = "Muvaffaqiyatli ulandi! ($data)";
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSuccess = false;
          _testResult = "Ulanib bo'lmadi. Python server yoqilganligini tekshiring.";
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isTesting = false);
      }
    }
  }

  void _save() {
    final url = _urlController.text.trim();
    if (url.isNotEmpty) {
      ApiConfig.setBaseUrl(url);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Backend manzili yangilandi: $url"),
          backgroundColor: const Color(0xFF16A34A),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: const [
          Icon(Icons.dns_rounded, color: AppColors.primary),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              "Python Backend Sozlamalari",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.darkText,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Kompyuteringizdagi Python backend manzili (FastAPI / Django):",
              style: TextStyle(fontSize: 12, color: AppColors.grayText),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _urlController,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                hintText: "http://192.168.1.15:8000/api/v1",
                hintStyle: const TextStyle(fontSize: 12),
              ),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),

            // Tezkor tanlash tugmalari
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _PresetChip(
                  label: "Emulyator (10.0.2.2)",
                  onTap: () => setState(() =>
                      _urlController.text = 'http://10.0.2.2:8000/api/v1'),
                ),
                _PresetChip(
                  label: "Localhost (127.0.0.1)",
                  onTap: () => setState(() =>
                      _urlController.text = 'http://127.0.0.1:8000/api/v1'),
                ),
                _PresetChip(
                  label: "Server (api.humokids.uz)",
                  onTap: () => setState(() =>
                      _urlController.text = 'https://api.humokids.uz/api/v1'),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Aloqani tekshirish tugmasi
            SizedBox(
              width: double.infinity,
              height: 38,
              child: OutlinedButton.icon(
                onPressed: _isTesting ? null : _testConnection,
                icon: _isTesting
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.wifi_find_rounded, size: 18),
                label: const Text("Aloqani tekshirish (/health)"),
              ),
            ),

            if (_testResult != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _isSuccess
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFFECEB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _testResult!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _isSuccess
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Bekor qilish"),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text("Saqlash", style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.darkText),
        ),
      ),
    );
  }
}

