import 'package:flutter/material.dart';
import 'package:fuodz/vendor/view_models/payment_accounts.vm.dart';
import 'package:fuodz/vendor/widgets/base.page.dart';
import 'package:fuodz/vendor/widgets/custom_list_view.dart';
import 'package:fuodz/vendor/widgets/list_items/payment_account.list_item.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:stacked/stacked.dart';

class PaymentAccountsPage extends StatelessWidget {
  const PaymentAccountsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PaymentAccountsViewModel>.reactive(
      viewModelBuilder: () => PaymentAccountsViewModel(context),
      onViewModelReady: (vm) => vm.initialise(),
      builder: (context, vm, child) {
        return BasePage(
          showAppBar: true,
          title: "Payment Accounts".tr(),
          appBarColor: Theme.of(context).primaryColor,
          appBarTextColor: Theme.of(context).textTheme.bodyLarge!.color,
          showLeadingAction: true,
          body: CustomListView(
            refreshController: vm.refreshController,
            canPullUp: true,
            canRefresh: true,
            onLoading: () => vm.fetchPaymentAccounts(false),
            onRefresh: vm.fetchPaymentAccounts,
            isLoading: vm.busy(vm.paymentAccounts),
            dataSet: vm.paymentAccounts,
            padding: EdgeInsets.symmetric(vertical: 20),
            itemBuilder: (context, index) {
              final paymentAccount = vm.paymentAccounts[index];
              return PaymentAccountListItem(
                paymentAccount,
                onEditPressed: () => vm.editPaymentAccount(paymentAccount),
                onStatusPressed: () =>
                    vm.togglePaymentAccountStatus(paymentAccount),
              );
            },
          ),
          fab: FloatingActionButton(
            child: Icon(
              Icons.add,
              color: Colors.white,
            ),
            onPressed: vm.newPaymentAccount,
            backgroundColor: Theme.of(context).primaryColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          ),
        );
      },
    );
  }
}
