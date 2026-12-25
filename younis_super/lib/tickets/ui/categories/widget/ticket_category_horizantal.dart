import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/tickets/ui/categories/category_controller.dart';
import 'package:fuodz/tickets/ui/ticket_movies/ticket_movie_controller.dart';
import 'package:fuodz/tickets/ui/ticket_movies/ticket_movie_view.dart';
import 'package:get/get.dart';
import 'package:fuodz/tickets/models/ticket_category_model.dart';

class TicketCategoryGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<CategoryController>(
      builder: (controller) {
        if (controller.categoriesDetail.value.data == null) {
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/background/my_image.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: Center(child: CircularProgressIndicator()),
          );
        } else {
          final data = controller.categoriesDetail.value.data!;
          if (data.isEmpty) {
            return Text("No data available");
          }
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/background/my_image.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
              ),
              itemCount: data.length,
              itemBuilder: (context, index) {
                final category = data[index];
                return GestureDetector(
                  onTap: () {
                    log('category id = ${category.id!}');
                    Get.put(() => TicketMoviesController());
                    Get.to(() => TicketMoviesView(id: category.id!));
                  },
                  child: CategoryTile(category: category),
                );
              },
            ),
          );
        }
      },
    );
  }
}

class CategoryTile extends StatelessWidget {
  final Data category;

  const CategoryTile({Key? key, required this.category}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: CustomOutline( 
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (category.photo != null)
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                ),
                child: Image.network(
                  category.photo!,
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                ),
                child: Image.asset(
                  'assets/images/place_holder.png',
                  fit: BoxFit.cover,
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: Text(
                  category.name ?? '',
                  style:
                      TextStyle(color: AppColor.shimmerBaseColor, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
