import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/constants/ui_data/home_card.dart';  
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:fuodz/ebook/controller/book_categories_controller.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class BooksByCategoryScreen extends StatelessWidget {
  final String categoryId;
  final String categoryName;
  BooksByCategoryScreen({required this.categoryId, required this.categoryName});

  final BookCategoryController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
       backgroundColor: PaintColor.appBarColor,
        title: Text(
          categoryName,
          style: TextStyle(color:Theme.of(context).textTheme.bodyMedium!.color),
        ),
      ),
      body:  
          Obx(() {
            if (controller.isLoading.value) {
              return Center(child: CircularProgressIndicator());
            }

            if (controller.isError.value) {
              return Center(
                  child: Text('Failed to load data. Please try again.',style: TextStyle(color:Theme.of(context).textTheme.bodyMedium!.color),));
            }

            if (controller.books.value.data!.isEmpty) {
              return Center(child: Text('No books available.',style: TextStyle(color:Theme.of(context).textTheme.bodyMedium!.color),));
            }

            return GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, 
              ),
              itemCount: controller.books.value.data!.length,
              itemBuilder: (context, index) {
                var book = controller.books.value.data![index];
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CutCard(
                    painter: HomeCard(), 
                    child: Card( 
                      color:PaintColor.tranColor, 
                      child: InkWell(
                        onTap: () async {
                          final link = Uri.tryParse(book.url ?? '');
                          if (link == null || !link.hasScheme || !await launchUrl(link)) {
                            Get.snackbar(book.name ?? 'Book', 'This book cannot be opened yet.',
                                backgroundColor: Colors.white, colorText: Colors.black);
                          }
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(
                                '${Api.webURL}/assets/uploads/ebooks/poster/${book.poster}',
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(Icons.menu_book_outlined, size: 40),
                              ),
                            ),
                          ),
                        ),
                            SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                book.name ?? 'No Name',
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Theme.of(context).textTheme.bodyMedium!.color,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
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
