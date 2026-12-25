
import 'dart:io';
import 'package:fuodz/E-School/data/models/paidFees.dart';
import 'package:fuodz/E-School/data/repositories/studentRepository.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

class FeesReceiptState {
  final String? successMessageKey;
  final String? errorMessage;
  final PaidFees? currentlyDownloading;
  final String? filePath;

  FeesReceiptState({
    this.successMessageKey,
    this.errorMessage,
    this.currentlyDownloading,
    this.filePath,
  });
}

class FeesReceiptController extends GetxController {
  final StudentRepository _studentRepository;
  var state = FeesReceiptState().obs; // Observable state

  FeesReceiptController(this._studentRepository);

  // Download fees receipt
  void downloadFeesReceipt({
    required int feesPaidId,
    required List<PaidFees> receiptList,
    required String fileNamePrefix,
  }) async {
    final currentIndex = receiptList.indexWhere(
      (element) => element.id == feesPaidId,
    );

    if (currentIndex == -1) return; // If the feesPaidId is not found

    state.value = FeesReceiptState(
      currentlyDownloading: receiptList[currentIndex],
    );

    try {
      final value = await _studentRepository.downloadFeesReceipt(
        feesPaidId: feesPaidId,
      );

      String filePath = "";
      final path = (await getApplicationDocumentsDirectory()).path;
      filePath =
          "$path/Fees Receipts/${fileNamePrefix}_fees_payment_receipt_on_${DateTime.now()}.pdf";

      final File file = File(filePath);
      if (!file.existsSync()) {
        await file.create(recursive: true);
      }
      await file.writeAsBytes(value);

      state.value = FeesReceiptState(
        successMessageKey: feesRecieptDownloadedKey,
        filePath: filePath,
        currentlyDownloading: receiptList[currentIndex],
      );
    } catch (e) {
      state.value = FeesReceiptState(
        errorMessage: e.toString(),
      );
    }
  }
}
