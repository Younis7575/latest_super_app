import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/tickets/ui/categories/category_controller.dart';
import 'package:fuodz/tickets/ui/ticket_movies/ticket_movie_controller.dart';
import 'package:fuodz/tickets/ui/ticket_movies/ticket_movie_view.dart';
import 'package:get/get.dart';
import 'package:fuodz/tickets/models/ticket_category_model.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

class TicketCategoryView extends StatelessWidget { 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: PaintColor.appBarColor,
          title: Text(
            'Categories Detail',
            style:
                TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
          ),
        ),
        body: GetBuilder<CategoryController>(
          builder: (controller) {
            if (controller.categoriesDetail.value.data == null) {
              return Center(child: CircularProgressIndicator());
            } else {
              final data = controller.categoriesDetail.value.data!;
              if (data.isEmpty) {
                return Text("No data available");
              }
              return GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                ),
                itemCount: data.length,
                itemBuilder: (context, index) {
                  final category = data[index];
                  return GestureDetector(
                      onTap: (() {
                        Get.put(TicketMoviesController())
                            .fetchTecketMovie(category.id!);
                        Get.to(() => TicketMoviesView(id: category.id!));
                      }),
                      child: CategoryTile(category: category));
                },
              );
            }
          },
        ));
  }
}

class CategoryTile extends StatelessWidget {
  final Data category;

  const CategoryTile({Key? key, required this.category}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: CutCard(
        painter: SquareCard(),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            // crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (category.photo != null)
                Container(
                  width: 60,
                  height: 80,
                  decoration: BoxDecoration(borderRadius: BorderRadius.zero),
                  child: Image.network(
                    category.photo!,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  height: 60,
                  decoration: BoxDecoration(borderRadius: BorderRadius.zero),
                  child: Image.asset(
                    'assets/images/place_holder.png',
                    fit: BoxFit.cover,
                  ),
                ),
              Center(
                child: Text(
                  category.name ?? '',
                  style: TextStyle(
                      color: PaintColor.textColor,
                      fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
