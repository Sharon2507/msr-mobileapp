import 'package:flutter/foundation.dart';

class RegistrationProvider extends ChangeNotifier {
  final Map<String, String> data = {};

  final Map<String, String> documents = {};

  bool confirmed = false;
  String? facePhotoName;
  Uint8List? facePhotoBytes;
  String? profilePhotoName;
  String? profilePhotoUrl;
  /// Camera image held for profile preview; upload as multipart when the API is wired.
  Uint8List? profilePhotoBytes;

  void set(String key, String value) {
    data[key] = value;
    notifyListeners();
  }

  void setDocument(String key, String fileName) {
    documents[key] = fileName;
    notifyListeners();
  }

  void registerFacePhoto(String fileName, Uint8List bytes) {
    facePhotoName = fileName;
    facePhotoBytes = bytes;
    profilePhotoName = fileName;
    profilePhotoUrl = null;
    profilePhotoBytes = bytes;
    documents['photo'] = fileName;
    notifyListeners();
  }

  void updateProfilePhoto(String fileName, Uint8List bytes) {
    profilePhotoName = fileName;
    profilePhotoUrl = null;
    profilePhotoBytes = bytes;
    notifyListeners();
  }

  /// Store the URL returned by a profile-photo upload endpoint.
  void setProfilePhotoUrl(String url) {
    profilePhotoUrl = url;
    profilePhotoBytes = null;
    notifyListeners();
  }

  void clearFacePhoto() {
    if (profilePhotoName == facePhotoName) {
      profilePhotoName = null;
      profilePhotoUrl = null;
      profilePhotoBytes = null;
    }
    facePhotoName = null;
    facePhotoBytes = null;
    documents.remove('photo');
    notifyListeners();
  }

  void confirm(bool value) {
    confirmed = value;
    notifyListeners();
  }

  void reset() {
    data.clear();
    documents.clear();
    confirmed = false;
    facePhotoName = null;
    facePhotoBytes = null;
    profilePhotoName = null;
    profilePhotoUrl = null;
    profilePhotoBytes = null;
    notifyListeners();
  }
}
