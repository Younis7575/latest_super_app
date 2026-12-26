import 'package:flutter/material.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/client/view_models/main_search.vm.dart';
import 'package:fuodz/widgets/custom_grid_view.dart';
import 'package:fuodz/widgets/custom_list_view.dart';
import 'package:fuodz/widgets/list_items/service.list_item.dart';
import 'package:fuodz/widgets/list_items/item_grid_card.dart';
import 'package:fuodz/widgets/states/search.empty.dart';
import 'package:velocity_x/velocity_x.dart';

class ServiceSearchResultView extends StatefulWidget {
  ServiceSearchResultView(this.vm, {Key? key}) : super(key: key);

  final MainSearchViewModel vm;
  @override
  State<ServiceSearchResultView> createState() =>
      _ServiceSearchResultViewState();
}

class _ServiceSearchResultViewState extends State<ServiceSearchResultView> {
  @override
  Widget build(BuildContext context) {
    final refreshController = widget.vm.refreshControllers.last;
    //
    return (widget.vm.search?.layoutType == null ||
            widget.vm.search?.layoutType == "grid")
        ? CustomGridView(
            padding: EdgeInsets.symmetric(vertical: 20),
            refreshController: refreshController,
            canPullUp: true,
            canRefresh: true,
            onRefresh: widget.vm.searchProducts,
            onLoading: () => widget.vm.searchProducts(initial: false),
            dataSet: widget.vm.services,
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            isLoading: widget.vm.busy(widget.vm.services),
            childAspectRatio: 0.9,
            separatorBuilder: (p0, p1) => UiSpacer.vSpace(10),
            emptyWidget: EmptySearch(type: "service"),
            itemBuilder: (ctx, index) {
              final service = widget.vm.services[index];
              return ItemGridCard(
                photo: (service.photos ?? []).isEmpty ? "" : service.photos!.first,
                name: service.name,
                shop: service.vendor.name,
                price: service.sellPrice,
                unit: " ${service.durationText}",
                discount: service.showDiscount ? service.discountPercentage : 0,
                onTap: () => widget.vm.servicePressed(service),
              );
            },
          )
        : 
        CustomListView(
            padding: EdgeInsets.symmetric(vertical: 20),
            refreshController: refreshController,
            canPullUp: true,
            canRefresh: true,
            onRefresh: widget.vm.searchProducts,
            onLoading: () => widget.vm.searchProducts(initial: false),
            dataSet: widget.vm.services,
            isLoading: widget.vm.busy(widget.vm.services),
            emptyWidget: EmptySearch(type: "service"),
            itemBuilder: (ctx, index) {
              final service = widget.vm.services[index];
              return ServiceListItem(
                service: service,
                onPressed: widget.vm.servicePressed,
                height: 80,
                imgW: 60,
              );
            },
            separatorBuilder: (p0, p1) => UiSpacer.vSpace(10),
          );
  }
}
