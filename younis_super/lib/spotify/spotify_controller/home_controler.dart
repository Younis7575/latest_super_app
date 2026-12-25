import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/genresmodel.dart';
import '../model/transactionlistmodel.dart';
import '../webservice/apiservices.dart';
import 'package:fuodz/spotify/model/transactionlistmodel.dart' as transaction;
import 'package:fuodz/spotify/model/transactionlistmodel.dart'
    as wallettransaction;

class HomeController extends GetxController {
  var genresModel = GenresModel().obs; // Use .obs for reactivity
  var transactionListModel = TransactionListModel().obs;
  var wallettransactionListModel = TransactionListModel().obs;
  var walletTransactionlist = <transaction.Result>[].obs;
  var transactionlist = <wallettransaction.Result>[].obs;

  var loading = false.obs;
  var walletloading = false.obs;
  var selectedIndex = 0.obs;
  var currentPage = "home".obs;
  var transactionTotalRows = 0.obs;
  var transactiontotalPage = 0.obs;
  var transactioncurrentPage = 0.obs;
  var transactionisMorePage = false.obs;

  var wallettransactionTotalRows = 0.obs;
  var wallettransactiontotalPage = 0.obs;
  var wallettransactioncurrentPage = 0.obs;
  var wallettransactionisMorePage = false.obs;

  var loadmore = false.obs;

  get sectionTypeList => null;

  get index => null;

  Future<void> getGenres() async {
    // loading.value = true; // Set loading state
    genresModel.value = await ApiService().genres(); // Update genresModel
    debugPrint("get_category status :==> ${genresModel.value.status}");
    debugPrint("get_category message :==> ${genresModel.value.message}");
    // loading.value = false; // Reset loading state
    
  }

  Future<void> getWalletTransactionList(int pageNo) async {
    // walletloading.value = true; // Set loading state
    wallettransactionListModel.value =
        await ApiService().transactionList(pageNo);
    debugPrint(
        "transactionListModel status :==> ${wallettransactionListModel.value.status}");
    debugPrint(
        "transactionListModel message :==> ${wallettransactionListModel.value.message}");

    if (wallettransactionListModel.value.status == 200) {
      setPodcastPaginationData(
          wallettransactionListModel.value.totalRows,
          wallettransactionListModel.value.totalPage,
          wallettransactionListModel.value.currentPage,
          wallettransactionListModel.value.morePage
          );

      if (wallettransactionListModel.value.result != null &&
          (wallettransactionListModel.value.result?.isNotEmpty ?? false)) {
        walletTransactionlist.assignAll(
            wallettransactionListModel.value.result!); // Reactive assignment
        debugPrint(
            "Wallet Transaction List length :==> ${walletTransactionlist.length}");
      }
    }
    // walletloading.value = false; // Reset loading state
  }

  Future<void> getTransactionList(int pageNo) async {
    // loading.value = true; // Set loading state

    transactionListModel.value = await ApiService()
        .wallettransactionList(pageNo); // Update transactionListModel
    debugPrint(
        "wallettransactionListModel status :==> ${transactionListModel.value.status}");
    debugPrint(
        "wallettransactionListModel message :==> ${transactionListModel.value.message}");

    if (transactionListModel.value.status == 200) {
      settransactionPaginationData(
          transactionListModel.value.totalRows,
          transactionListModel.value.totalPage,
          transactionListModel.value.currentPage,
          transactionListModel.value.morePage);

      if (transactionListModel.value.result != null &&
          (transactionListModel.value.result?.isNotEmpty ?? false)) {
        transactionlist.assignAll(transactionListModel.value.result!);
        debugPrint("Transaction List length :==> ${transactionlist.length}");
      }
    }
    // loading.value = false;
  }

  var _selectedTab = 0.obs;

  int get selectedTab => _selectedTab.value;

  void setTabPosition(int newTabPosition) {
    _selectedTab.value = newTabPosition;
  }

  setSelectedTab(index) {
    selectedIndex.value = index;
  }

  void setLoadMore(bool value) {
    loadmore.value = value; // Update loadmore
  }

  void setPodcastPaginationData(
      int? totalRows, int? totalPage, int? currentPage, bool? isMorePage) {
    transactioncurrentPage.value = currentPage ?? 0;
    transactionTotalRows.value = totalRows ?? 0;
    transactiontotalPage.value = totalPage ?? 0;
    transactionisMorePage.value = isMorePage ?? false;
  }

  void settransactionPaginationData(
      int? totalRows, int? totalPage, int? currentPage, bool? isMorePage) {
    wallettransactioncurrentPage.value = currentPage ?? 0;
    wallettransactionTotalRows.value = totalRows ?? 0;
    wallettransactiontotalPage.value = totalPage ?? 0;
    wallettransactionisMorePage.value = isMorePage ?? false;
  }

  void setLoading(bool isLoading) {
    loading.value = isLoading;
    walletloading.value = isLoading;
  }

  void MusicDetailController(int index) {
    selectedIndex.value = index; // Update selected index
  }

  void setCurrentPage(String pageName) {
    currentPage.value = pageName; // Update current page
  }

  void clearProvider() {
    walletTransactionlist.clear(); // Clear wallet transactions
    transactionListModel.value = TransactionListModel(); // Reset model
    transactioncurrentPage.value = 0;
    transactiontotalPage.value = 0;
    wallettransactioncurrentPage.value = 0;
    wallettransactiontotalPage.value = 0;
    transactionlist.clear(); // Clear transaction list
    _selectedTab.value = 0; // Reset selected tab
  }
}
