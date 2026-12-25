import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:fuodz/banking/core/utils/dimensions.dart'; 
import 'package:get/get.dart';
import 'package:fuodz/banking/core/helper/string_format_helper.dart';
import 'package:fuodz/banking/core/utils/my_strings.dart';
import 'package:fuodz/banking/data/model/dashboard/dashboard_response_model.dart';
import 'package:fuodz/banking/data/model/global/response_model/response_model.dart';
import 'package:fuodz/banking/data/repo/home/home_repo.dart';
import 'package:fuodz/banking/views/components/snackbar/show_custom_snackbar.dart';

class BankingHomeController extends GetxController {
  HomeRepo repo;
  // GeneralSettingRepo generalSettingRepo;
  BankingHomeController({required this.repo, });

  bool isLoading = true;
  String username = "";
  String email = "";
  String balance = "";
  String accountNumber = "";
  String accountName = "";
  String currency = "";
  String currencySymbol = "";
  String imagePath = "";

  List<LatestDebitsData> debitsLists = [];
  List<Widget> moduleList = [];
  configureMenuItem() async { 
    moduleList = await repo.apiClient.getModuleList();
    // currency = repo.apiClient.getCurrencyOrUsername();
    currencySymbol = repo.apiClient.getCurrencyOrUsername(isSymbol: true);
    update(); 
  }

  Future<void> loadData() async {
    configureMenuItem();
    // moduleList = repo.apiClient.getModuleList();
    currency = Consts.currency;
    currencySymbol = Consts.currencySymbol;
    ResponseModel responseModel = await repo.getData();

    debitsLists.clear();

    if (responseModel.statusCode == 200) {
      DashboardResponseModel model = DashboardResponseModel.fromJson(
          jsonDecode(responseModel.responseJson));
      if (model.status.toString().toLowerCase() == 'success') {
        username = model.data?.user?.username ?? "";
        email = model.data?.user?.email ?? "";
        accountNumber = model.data?.user?.accountNumber ?? "";
        imagePath = model.data?.user?.image ?? '';
        balance = Converter.formatNumber(model.data?.user?.balance ?? "");

        List<LatestCreditsData>? tempCreditList =
            model.data?.latestCredits?.data;
        if (tempCreditList != null && tempCreditList.isNotEmpty) {
          for (var element in tempCreditList) {
            debitsLists.add(LatestDebitsData(
                amount: element.amount,
                charge: element.charge,
                postBalance: element.postBalance,
                trxType: element.trxType,
                trx: element.trx,
                details: element.details,
                remark: element.details,
                createdAt: element.createdAt,
                updatedAt: element.updatedAt));
          }
        }

        List<LatestDebitsData>? tempDebitList = model.data?.latestDebits?.data;
        if (tempDebitList != null && tempDebitList.isNotEmpty) {
          debitsLists.addAll(tempDebitList);
        }
      } else {
        CustomSnackBar.error(
          errorList: model.message?.error ?? [MyStrings.somethingWentWrong],
        );
      }
    } else {
      if (responseModel.statusCode == 503) {
        changeNoInternetStatus(true);
      }
      CustomSnackBar.error(
        errorList: [responseModel.message],
      );
    }

    isLoading = false;
    update();
    // await repo.refreshGeneralSetting();
    // moduleList = repo.apiClient.getModuleList();
    update();
  }

  bool noInternet = false;
  void changeNoInternetStatus(bool status) {
    noInternet = status;
    update();
  }
}
