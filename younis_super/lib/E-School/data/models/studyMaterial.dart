import 'package:fuodz/utils/safe.dart';
enum StudyMaterialType { file, youtubeVideo, uploadedVideoUrl, other }

StudyMaterialType getStudyMaterialType(int type) {
  if (type == 1) {
    return StudyMaterialType.file;
  }
  if (type == 2) {
    return StudyMaterialType.youtubeVideo;
  }
  if (type == 3) {
    return StudyMaterialType.uploadedVideoUrl;
  }

  return StudyMaterialType.other;
}

class StudyMaterial {
  late final StudyMaterialType studyMaterialType;

  late final int id;
  late final String fileName;
  late final String fileThumbnail;
  late final String fileUrl;
  late final String fileExtension;

  StudyMaterial.fromJson(Map<String, dynamic> json) {
    studyMaterialType = getStudyMaterialType(Safe.integer(Safe.str(json['type'] ?? "0")));

    id = Safe.integer(json['id'] ?? 0);
    fileName = Safe.str(json['file_name'] ?? "");
    fileThumbnail = Safe.str(json['file_thumbnail'] ?? "");
    fileUrl = Safe.str(json['file_url'] ?? "");
    fileExtension = Safe.str(json['file_extension'] ?? "");
  }
}
