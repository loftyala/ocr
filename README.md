# ocr

A new Flutter project.

## Getting Started

# OCR Form Extractor

A Flutter mobile application that captures images, extracts text using Google Cloud Vision API, autofills forms, and generates PDFs.

## Features

🔹 **Image Capture/Upload**: Take photos or select images from gallery
🔹 **OCR Text Extraction**: Uses Google Cloud Vision API for accurate text recognition
🔹 **Smart Form Autofill**: Automatically extracts and fills name, email, phone, date, and ID fields
🔹 **PDF Generation**: Creates formatted PDFs with extracted data and original OCR text
🔹 **Share & Print**: Save locally, share via apps, or print directly

## Setup Instructions

### 1. Google Cloud Vision API Setup

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing one
3. Enable the **Cloud Vision API**
4. Create credentials (API Key)
5. Copy your API key

### 2. Configure API Key

Open `lib/ocr_service.dart` and replace `YOUR_API_KEY_HERE` with your actual API key:

```dart
static const String _apiKey = 'your_actual_api_key_here';
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the App

```bash
flutter run
```

## App Workflow

1. **Capture/Upload Image** → Take photo or select from gallery
2. **OCR Processing** → Send to Google Vision API for text extraction
3. **Form Autofill** → Parse text and populate form fields
4. **Review & Edit** → User can modify extracted data
5. **Generate PDF** → Create formatted document with data
6. **Save/Share/Print** → Multiple output options

## File Structure

```
lib/
├── main.dart           # App entry point and navigation
├── image_page.dart     # Image capture/upload interface
├── form_page.dart      # Form editing and PDF generation
├── ocr_service.dart    # Google Vision API integration
└── pdf_service.dart    # PDF generation and file handling
```

## Dependencies

- `image_picker` - Camera and gallery access
- `camera` - Camera functionality
- `http` - API communication
- `pdf` - PDF document generation
- `printing` - Print functionality
- `path_provider` - File system access
- `share_plus` - Share functionality

## Permissions

The app requires the following permissions:

**Android** (automatically added):
- Camera access
- Storage read/write
- Internet access

**iOS** (automatically added):
- Camera usage
- Photo library access

## Text Extraction Patterns

The app uses regex patterns to extract:

- **Email**: `[\w\.-]+@[\w\.-]+\.\w+`
- **Phone**: `(\+?\d{1,3}[-.\s]?)?\(?\d{3}\)?[-.\s]?\d{3}[-.\s]?\d{4}`
- **Date**: `\d{1,2}[/-]\d{1,2}[/-]\d{2,4}`
- **ID Number**: `\b\d{8,12}\b`
- **Name**: Pattern matching or first clean text line

## Troubleshooting

### API Key Issues
- Ensure your API key is valid and has Vision API access
- Check that billing is enabled on your Google Cloud project
- Verify the API key has proper permissions

### Camera/Gallery Issues
- Check that permissions are granted in device settings
- Ensure the app has camera and storage permissions

### PDF Generation Issues
- Verify storage permissions are granted
- Check available device storage space

## Platform Support

- ✅ Android
- ✅ iOS
- ⚠️ Web (limited camera support)
- ⚠️ Desktop (limited camera support)

## License

This project is open source and available under the [MIT License](LICENSE).
