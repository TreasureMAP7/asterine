import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:frontend/config/theme.dart';
import 'package:frontend/services/application.dart';

class BusinessAppFormPage extends StatefulWidget {
  final int restaurantId;
  final String type;

  const new({super.key, required this.restaurantId, this.type = 'employment'});

  @override
  State<BusinessAppFormPage> createState() => _BusinessAppFormPageState();
}

class _BusinessAppFormPageState extends State<BusinessAppFormPage> {
  final _messageController = TextEditingController();
  PlatformFile? _selectedFile;

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final List<PlatformFile> result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result.isNotEmpty) {
      final file = result.first;

      if (!file.name.toLowerCase().endsWith('.pdf')) {
        setState(() => _error = "Only PDF files are allowed");
        return;
      }

      setState(() {
        _selectedFile = file;
        _error = null;
      });
    }
  }

  Future<void> _submitApplication() async {
    if (_messageController.text.trim().isEmpty) {
      setState(() => _error = "Message cannot be empty");
      return;
    }
    if (_selectedFile == null) {
      setState(() => _error = "Please attach a PDF file");
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (widget.type == "employment") {
        await ApplicationService.createApplications(
          data: {
            'restaurantId': widget.restaurantId.toString(),
            'message': _messageController.text.trim(),
          },
          file: _selectedFile!,
        );
      } else if (widget.type == "resign") {
        await ApplicationService.createResign(
          data: {'message': _messageController.text.trim()},
          file: _selectedFile!,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Application submitted successfully!")),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.type == 'employment' ? "Job Application" : "Resignation",
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.type == 'employment'
                    ? "Apply to this Restaurant"
                    : "Submit Resignation",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Please provide a brief message and attach your PDF document.",
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),

              TextField(
                controller: _messageController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: "Message",
                  hintText: "Introduce yourself or state your reason...",
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),

              InkWell(
                onTap: _loading ? null : _pickFile,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(4),
                    color: Colors.grey.shade50,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.attach_file, color: Colors.grey.shade600),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _selectedFile?.name ??
                              "Tap to select file, PDF file only",
                          style: TextStyle(
                            color: _selectedFile != null
                                ? Colors.black
                                : Colors.grey.shade600,
                            fontWeight: _selectedFile != null
                                ? FontWeight.w500
                                : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (_selectedFile != null)
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            size: 20,
                            color: Colors.red,
                          ),
                          onPressed: _loading
                              ? null
                              : () => setState(() => _selectedFile = null),
                        ),
                    ],
                  ),
                ),
              ),

              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  style: const TextStyle(color: Colors.red, fontSize: 14),
                ),
              ],

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.businessMain,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: _loading ? null : _submitApplication,
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text(
                          "Submit Application",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
