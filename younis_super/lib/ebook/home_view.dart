
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/home_card.dart'; 
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/ebook/controller/book_categories_controller.dart';
import 'package:fuodz/ebook/views/ebook_product_view.dart';
import 'package:get/get.dart';

class EbookHomeScreen extends StatelessWidget {
  final BookCategoryController controller = Get.put(BookCategoryController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Home Screen',
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        if (controller.isError.value) {
          return Center(child: Text('Failed to load data. Please try again.'));
        }

        if (controller.bookCategory.value.data == null ||
            controller.bookCategory.value.data!.isEmpty) {
          return Center(child:CircularProgressIndicator());
        }

        return GridView.builder(
          // padding: EdgeInsets.all(8.0),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, 
            // mainAxisSpacing: 8.0,
            // crossAxisSpacing: 8.0,
            // childAspectRatio: 0.75,  
          ),
          itemCount: controller.bookCategory.value.data!.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: CutCard(
                painter: HomeCard(),
                child: Card(
                  color: PaintColor.tranColor, 
                  child: InkWell(
                    onTap: () {
                      controller.fetchBooksByCategory(
                          controller.bookCategory.value.data![index].id.toString());
                      Get.to(() => BooksByCategoryScreen(
                            categoryId: controller
                                .bookCategory.value.data![index].id
                                .toString(),
                            categoryName: controller.bookCategory.value.data![index].name
                                .toString(),
                          ));
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(
                                controller.bookCategory.value.data![index].photo ?? "",
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(Icons.menu_book_outlined, size: 40),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          controller.bookCategory.value.data![index].name.toString(),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium!.color,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
