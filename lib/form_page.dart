import 'package:flutter/material.dart';
import 'pdf_service.dart';

class FormPage extends StatefulWidget {
  final Map<String, String> extractedData;
  final String rawOcrText;
  final String imagePath;

  const FormPage({
    super.key,
    required this.extractedData,
    required this.rawOcrText,
    required this.imagePath,
  });

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _dateController;
  late TextEditingController _idController;
  
  bool _isGeneratingPdf = false;
  String? _generatedPdfPath;

  @override
  void initState() {
    super.initState();
    
    // Initialize controllers with extracted data
    _nameController = TextEditingController(text: widget.extractedData['name'] ?? '');
    _emailController = TextEditingController(text: widget.extractedData['email'] ?? '');
    _phoneController = TextEditingController(text: widget.extractedData['phone'] ?? '');
    _dateController = TextEditingController(text: widget.extractedData['date'] ?? '');
    _idController = TextEditingController(text: widget.extractedData['id'] ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    _idController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review & Edit Form'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.edit_document,
                        size: 48,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Extracted Form Data',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Review and edit the extracted information before generating PDF',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Form fields
              _buildFormField(
                controller: _nameController,
                label: 'Full Name',
                icon: Icons.person,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              _buildFormField(
                controller: _emailController,
                label: 'Email Address',
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$');
                    if (!emailRegex.hasMatch(value)) {
                      return 'Please enter a valid email address';
                    }
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              _buildFormField(
                controller: _phoneController,
                label: 'Phone Number',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 16),

              _buildFormField(
                controller: _dateController,
                label: 'Date',
                icon: Icons.calendar_today,
                keyboardType: TextInputType.datetime,
              ),

              const SizedBox(height: 16),

              _buildFormField(
                controller: _idController,
                label: 'ID Number',
                icon: Icons.badge,
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 30),

              // Generate PDF button
              ElevatedButton.icon(
                onPressed: _isGeneratingPdf ? null : _generatePdf,
                icon: _isGeneratingPdf 
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.picture_as_pdf),
                label: Text(_isGeneratingPdf ? 'Generating PDF...' : 'Generate PDF'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),

              // PDF actions (shown after PDF is generated)
              if (_generatedPdfPath != null) ...[
                const SizedBox(height: 20),
                Card(
                  color: Colors.green.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.green.shade700),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'PDF generated successfully!',
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _sharePdf(),
                                icon: const Icon(Icons.share),
                                label: const Text('Share'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _printPdf(),
                                icon: const Icon(Icons.print),
                                label: const Text('Print'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // Raw OCR text preview
              ExpansionTile(
                title: const Text('Raw OCR Text'),
                leading: const Icon(Icons.text_snippet),
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Text(
                      widget.rawOcrText.isNotEmpty ? widget.rawOcrText : 'No text extracted',
                      style: const TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }

  Future<void> _generatePdf() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isGeneratingPdf = true;
    });

    try {
      // Collect current form data
      final formData = {
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'date': _dateController.text.trim(),
        'id': _idController.text.trim(),
      };

      // Generate PDF
      final pdfPath = await PdfService.generatePdf(
        extractedData: formData,
        rawOcrText: widget.rawOcrText,
        imagePath: widget.imagePath,
      );

      if (pdfPath != null) {
        setState(() {
          _generatedPdfPath = pdfPath;
        });
        
        _showSuccessSnackBar('PDF saved to device');
      } else {
        _showErrorSnackBar('Failed to generate PDF');
      }
    } catch (e) {
      _showErrorSnackBar('Error generating PDF: $e');
    } finally {
      setState(() {
        _isGeneratingPdf = false;
      });
    }
  }

  Future<void> _sharePdf() async {
    if (_generatedPdfPath != null) {
      await PdfService.sharePdf(_generatedPdfPath!);
    }
  }

  Future<void> _printPdf() async {
    if (_generatedPdfPath != null) {
      await PdfService.printPdf(_generatedPdfPath!);
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
