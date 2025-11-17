import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class OcrService {
  // Replace with your Google Cloud Vision API key
  static const String _apiKey = 'YOUR_API_KEY_HERE';
  static const String _baseUrl = 'https://vision.googleapis.com/v1/images:annotate';

  /// Extracts text from an image using Google Cloud Vision API
  /// 
  /// [imageFile] - The image file to process
  /// Returns the extracted text or null if extraction fails
  static Future<String?> extractTextFromImage(File imageFile) async {
    try {
      // Convert image to base64
      final Uint8List imageBytes = await imageFile.readAsBytes();
      final String base64Image = base64Encode(imageBytes);

      // Prepare the request body
      final Map<String, dynamic> requestBody = {
        'requests': [
          {
            'image': {
              'content': base64Image,
            },
            'features': [
              {
                'type': 'DOCUMENT_TEXT_DETECTION',
              }
            ],
          }
        ],
      };

      // Make the API call
      final response = await http.post(
        Uri.parse('$_baseUrl?key=$_apiKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        
        // Extract text from the response
        if (responseData['responses'] != null && 
            responseData['responses'].isNotEmpty &&
            responseData['responses'][0]['fullTextAnnotation'] != null) {
          return responseData['responses'][0]['fullTextAnnotation']['text'];
        } else {
          print('No text found in the image');
          return null;
        }
      } else {
        print('API Error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error extracting text: $e');
      return null;
    }
  }

  /// Parses extracted text to find specific information using regex patterns
  /// 
  /// [text] - The raw OCR text to parse
  /// Returns a map with extracted fields
  static Map<String, String> parseExtractedText(String text) {
    final Map<String, String> extractedData = {
      'name': '',
      'email': '',
      'phone': '',
      'date': '',
      'id': '',
    };

    // Email pattern: basic email validation
    final emailRegex = RegExp(r'[\w\.-]+@[\w\.-]+\.\w+', caseSensitive: false);
    final emailMatch = emailRegex.firstMatch(text);
    if (emailMatch != null) {
      extractedData['email'] = emailMatch.group(0) ?? '';
    }

    // Phone pattern: supports various formats
    final phoneRegex = RegExp(r'(\+?\d{1,3}[-.\s]?)?\(?\d{3}\)?[-.\s]?\d{3}[-.\s]?\d{4}');
    final phoneMatch = phoneRegex.firstMatch(text);
    if (phoneMatch != null) {
      extractedData['phone'] = phoneMatch.group(0) ?? '';
    }

    // Date pattern: supports MM/DD/YYYY, DD/MM/YYYY, MM-DD-YYYY formats
    final dateRegex = RegExp(r'\b\d{1,2}[/-]\d{1,2}[/-]\d{2,4}\b');
    final dateMatch = dateRegex.firstMatch(text);
    if (dateMatch != null) {
      extractedData['date'] = dateMatch.group(0) ?? '';
    }

    // ID number pattern: 8-12 digits
    final idRegex = RegExp(r'\b\d{8,12}\b');
    final idMatch = idRegex.firstMatch(text);
    if (idMatch != null) {
      extractedData['id'] = idMatch.group(0) ?? '';
    }

    // Name extraction: look for "Name:" followed by text, or use first non-empty line
    final nameRegex = RegExp(r'(?:name|full name|first name|last name):\s*([^\n\r]+)', caseSensitive: false);
    final nameMatch = nameRegex.firstMatch(text);
    if (nameMatch != null) {
      extractedData['name'] = nameMatch.group(1)?.trim() ?? '';
    } else {
      // Fallback: use first non-empty line that doesn't contain numbers or special characters
      final lines = text.split('\n');
      for (String line in lines) {
        final trimmedLine = line.trim();
        if (trimmedLine.isNotEmpty && 
            !trimmedLine.contains(RegExp(r'[\d@#$%^&*()_+=\[\]{}|;:,.<>?]')) &&
            trimmedLine.length > 2 && 
            trimmedLine.length < 50) {
          extractedData['name'] = trimmedLine;
          break;
        }
      }
    }

    return extractedData;
  }

  /// Validates if the API key is configured
  static bool isApiKeyConfigured() {
    return _apiKey != 'YOUR_API_KEY_HERE' && _apiKey.isNotEmpty;
  }
}
