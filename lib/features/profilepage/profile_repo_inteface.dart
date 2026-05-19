import 'dart:typed_data';
import 'package:project/features/profilepage/models/certification_model.dart';
import 'package:project/features/profilepage/models/education_model.dart';
import 'package:project/features/profilepage/models/experience_model.dart';
import 'package:project/features/profilepage/models/profile_model.dart';

abstract class IProfileRepository {
  Future<String> updateProfilePicture(
    Uint8List bytes,
    String fileName,
    String token,
  );
  Future<String> updateCoverPhoto(
    Uint8List bytes,
    String fileName,
    String token,
  );
  Future<String> updateResume(Uint8List bytes, String fileName, String token);
  Future<void> deleteResume(String token);
  Future<void> addExperience(ExperienceModel experience, String token);
  Future<void> updateExperience(
    ExperienceModel experience,
    String experienceId,
    String token,
  );
  Future<void> deleteExperience(String experienceId, String token);
  Future<void> addEducation(EducationModel education, String token);
  Future<Map<String, dynamic>> updateEducation(
    String id,
    EducationModel education,
    String token,
  );
  Future<void> deleteEducation(String id, String token);
  // Future<void> deleteEducation(String educationId, String token);
  Future<void> addCertification(CertificationModel certification, String token);
  Future<void> updateCertification(
    CertificationModel certification,
    String certificationId,
    String token,
  );
  Future<void> deleteCertification(String certificationId, String token);
  Future<Map<String, dynamic>> addSkill(String skill, String token);
  Future<void> deleteSkill(String skillId, String token);
  Future<void> updateProfileVisibility(String visibility, String token);
  Future<ProfileModel> updateUserProfile(ProfileModel profile, String token);
  Future<ProfileModel> getUserProfile(String token);
  Future<ProfileModel> getOtherUserProfile(String userId, String token);
  Future<void> deleteProfilePicture(String token);
  Future<void> deleteCoverPhoto(String token);
}
