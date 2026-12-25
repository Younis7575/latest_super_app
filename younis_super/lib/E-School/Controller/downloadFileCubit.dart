import 'dart:io';
import 'package:dio/dio.dart';
import 'package:fuodz/E-School/data/models/studyMaterial.dart';
import 'package:fuodz/E-School/data/repositories/subjectRepository.dart';
import 'package:fuodz/E-School/utils/errorMessageKeysAndCodes.dart';
import 'package:external_path/external_path.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class DownloadFileState {
  // Base class for states
}

class DownloadFileInitial extends DownloadFileState {}

class DownloadFileInProgress extends DownloadFileState {
  final double uploadedPercentage;

  DownloadFileInProgress(this.uploadedPercentage);
}

class DownloadFileSuccess extends DownloadFileState {
  final String downloadedFileUrl;

  DownloadFileSuccess(this.downloadedFileUrl);
}

class DownloadFileProcessCanceled extends DownloadFileState {}

class DownloadFileFailure extends DownloadFileState {
  final String errorMessage;

  DownloadFileFailure(this.errorMessage);
}

class DownloadFileController extends GetxController {
  final SubjectRepository _subjectRepository;

  final state = Rx<DownloadFileState>(DownloadFileInitial());
  CancelToken _cancelToken = CancelToken();

  DownloadFileController(this._subjectRepository);


  void _downloadedFilePercentage(double percentage) {
    state.value = DownloadFileInProgress(percentage);
  }

  Future<void> writeFileFromTempStorage({
    required String sourcePath,
    required String destinationPath,
  }) async {
    final tempFile = File(sourcePath);
    final byteData = await tempFile.readAsBytes();
    final downloadedFile = File(destinationPath);

    // Write into downloaded file
    await downloadedFile.writeAsBytes(
      byteData.buffer
          .asUint8List(byteData.offsetInBytes, byteData.lengthInBytes),
    );
  }

  Future<void> downloadFile(
      StudyMaterial studyMaterial, bool storeInExternalStorage,) async {
    _cancelToken = CancelToken();
    state.value = DownloadFileInProgress(0.0);
    try {
      if (storeInExternalStorage) {
        Future<void> thingsToDoAfterPermissionIsGiven(
            bool isPermissionGranted) async {
          final Directory tempDir = await getTemporaryDirectory();
          final tempFileSavePath =
              "${tempDir.path}/${studyMaterial.fileName}.${studyMaterial.fileExtension}";

          await _subjectRepository.downloadStudyMaterialFile(
            cancelToken: _cancelToken,
            savePath: tempFileSavePath,
            updateDownloadedPercentage: _downloadedFilePercentage,
            url: studyMaterial.fileUrl,
          );

          String downloadFilePath = Platform.isAndroid && isPermissionGranted
              ? (await ExternalPath.getExternalStoragePublicDirectory(
                  ExternalPath.DIRECTORY_DOWNLOAD))
              : (await getApplicationDocumentsDirectory()).path;

          downloadFilePath =
              "$downloadFilePath/${studyMaterial.fileName}.${studyMaterial.fileExtension}";

          await writeFileFromTempStorage(
            sourcePath: tempFileSavePath,
            destinationPath: downloadFilePath,
          );

          state.value =
              DownloadFileSuccess(downloadFilePath);
        }

        final permission = await Permission.storage.request();
        if (permission.isGranted) {
          await thingsToDoAfterPermissionIsGiven(true);
        } else if (permission.isPermanentlyDenied) {
          try {
            await thingsToDoAfterPermissionIsGiven(false);
          } catch (e) {
            if (e.toString() != ErrorMessageKeysAndCode.fileNotFoundErrorCode) {
              state.value = DownloadFileFailure(
                      ErrorMessageKeysAndCode.permissionNotGivenCode)
                 ;
              openAppSettings();
            } else {
              state.value =
                  DownloadFileFailure(e.toString());
            }
          }
        } else {
          state.value = DownloadFileFailure(
                  ErrorMessageKeysAndCode.permissionNotGivenCode)
             ;
        }
      } else {
        final Directory tempDir = await getTemporaryDirectory();
        final savePath =
            "${tempDir.path}/${studyMaterial.fileName}.${studyMaterial.fileExtension}";

        await _subjectRepository.downloadStudyMaterialFile(
          cancelToken: _cancelToken,
          savePath: savePath,
          updateDownloadedPercentage: _downloadedFilePercentage,
          url: studyMaterial.fileUrl,
        );

        state.value = DownloadFileSuccess(savePath);
      }
    } catch (e) {
      if (_cancelToken.isCancelled) {
        state.value = DownloadFileProcessCanceled();
      } else {
        state.value = DownloadFileFailure(e.toString());
      }
    }
  }

  void cancelDownloadProcess() {
    _cancelToken.cancel();
  }
}
