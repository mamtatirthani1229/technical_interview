# Flutter OCR Scanner

## Features

- Card Scanner
- Passbook Scanner
- OCR using ML Kit
- Manual Parsing Logic
- Luhn Validation
- Unit Tests

## Libraries Used

- image_picker
- google_mlkit_text_recognition
- permission_handler

## Steps to Run

1. flutter pub get
2. flutter run

## Assumptions

- OCR may fail on extremely blurry images
- Card holder name may not always be present
- Passbook formats vary across banks

## Edge Cases Handled

- O vs 0
- I vs 1
- Multiple numbers
- Invalid cards
- Missing fields