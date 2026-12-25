

import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:fuodz/spotify/model/earncointransactionlistmodel.dart' as transaction;

import '../model/earncoinmodel.dart';
import '../model/earncointransactionlistmodel.dart';
import '../model/successmodel.dart';
import '../webservice/apiservices.dart';

class RewardController extends GetxController {
  Earncoinmodel earncoinsModel = Earncoinmodel();
  SuccessModel earntransactionmodel = SuccessModel();
  EarnCoindTransactionListModel earntransactionlistmodel =
      EarnCoindTransactionListModel();

  var loadmore = false.obs;
  var isLoading = false.obs;
  var loading = false.obs;
  var transactionlist = <transaction.Result>[].obs;

  int? totalRows, totalPage, currentPage;
  var isMorePage = false.obs;

  void setLoading(bool isloading) {
    isLoading.value = isloading;
    loading.value = isloading;
  }

  void clearProvider() {
    transactionlist.clear();
    currentPage = 0;
    totalPage = 0;
  }

  void setPaginationData(
      int? totalRows, int? totalPage, int? currentPage, bool? isMorePage) {
    this.currentPage = currentPage;
    this.totalRows = totalRows;
    this.totalPage = totalPage;
    this.isMorePage.value = isMorePage!;
  }

  Future<void> getEarnCoins() async {
    setLoading(true);
    earncoinsModel = await ApiService().getearncoins();
    debugPrint("earncoinsModel status :==> ${earncoinsModel.status}");
    debugPrint("earncoinsModel message :==> ${earncoinsModel.message}");

    setLoading(false);
  }

  Future<void> getEarnTransactions(String coin, String type) async {
    loading.value = true;
    earntransactionmodel = await ApiService().getearntransaction(coin, type);
    debugPrint(
        "earntransactionmodel status :==> ${earntransactionmodel.status}");
    debugPrint(
        "earntransactionmodel message :==> ${earntransactionmodel.message}");

    loading.value = false;
  }

  void setLoadMore(bool loadmore) {
    this.loadmore.value = loadmore;
  }

  Future<void> getEarnTransactionsList(int pageNo) async {
    setLoading(true);
    earntransactionlistmodel =
        await ApiService().getearntransactionlist(pageNo);
    debugPrint(
        "earntransactionlistmodel status :==> ${earntransactionlistmodel.status}");
    debugPrint(
        "earntransactionlistmodel message :==> ${earntransactionlistmodel.message}");

    if (earntransactionlistmodel.status == 200) {
      setPaginationData(
          earntransactionlistmodel.totalRows,
          earntransactionlistmodel.totalPage,
          earntransactionlistmodel.currentPage,
          earntransactionlistmodel.morePage);

      if (earntransactionlistmodel.result != null &&
          (earntransactionlistmodel.result?.length ?? 0) > 0) {
        for (var i = 0;
            i < (earntransactionlistmodel.result?.length ?? 0);
            i++) {
          transactionlist
              .add(earntransactionlistmodel.result?[i] ?? transaction.Result());
        }

        // Remove duplicates based on id
        final Map<int, transaction.Result> postMap = {};
        transactionlist.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        transactionlist.assignAll(postMap.values.toList());

        setLoadMore(false);
      }
    }
    setLoading(false);
  }
}
