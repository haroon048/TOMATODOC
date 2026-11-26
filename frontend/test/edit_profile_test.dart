import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/user_model.dart';
import 'package:frontend/services/cloudinary_service.dart';

void main() {
  group('UserModel', () {
    test('round-trips fullName, email and photoUrl through JSON', () {
      const photoUrl =
          'https://res.cloudinary.com/jevhaphy/image/upload/v1/tomatodoc/avatar.jpg';
      final user = UserModel(
        id: 'uid-1',
        fullName: 'Ali Khan',
        email: 'ali@example.com',
        photoUrl: photoUrl,
      );
      final restored = UserModel.fromJson(user.toJson());
      expect(restored.id, 'uid-1');
      expect(restored.fullName, 'Ali Khan');
      expect(restored.email, 'ali@example.com');
      expect(restored.photoUrl, photoUrl);
    });

    test('fromJson tolerates a missing photoUrl', () {
      final user = UserModel.fromJson({
        'id': 'uid-2',
        'fullName': 'Sara',
        'email': 'sara@example.com',
      });
      expect(user.photoUrl, isNull);
    });

    test('copyWith keeps unchanged fields', () {
      final user = UserModel(
        id: 'uid-3',
        fullName: 'Ali Khan',
        email: 'ali@example.com',
      );
      final updated = user.copyWith(fullName: 'Ali Ahmed');
      expect(updated.id, 'uid-3');
      expect(updated.fullName, 'Ali Ahmed');
      expect(updated.email, 'ali@example.com');
      expect(updated.photoUrl, isNull);
      final withPhoto = user.copyWith(
        photoUrl: 'https://example.com/photo.jpg',
      );
      expect(withPhoto.fullName, 'Ali Khan');
      expect(withPhoto.photoUrl, 'https://example.com/photo.jpg');
    });
  });

  group('CloudinaryService', () {
    test('upload endpoint targets the TOMATODOC cloud and preset', () {
      expect(CloudinaryService.cloudName, 'jevhaphy');
      expect(CloudinaryService.uploadPreset, 'luxora_upload');
      expect(CloudinaryService.folder, 'tomatodoc');
      expect(
        CloudinaryService.uploadUri.toString(),
        'https://api.cloudinary.com/v1_1/jevhaphy/image/upload',
      );
    });
  });
}
