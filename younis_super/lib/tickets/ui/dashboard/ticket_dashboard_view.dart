import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart'; 
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/square_card.dart'; 
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/tickets/ui/categories/category_controller.dart';
import 'package:fuodz/tickets/ui/dashboard/ticket_dashboard_controller.dart';
import 'package:fuodz/tickets/ui/ticket_detail/ticket_detail_binding.dart';
import 'package:fuodz/tickets/ui/ticket_movies/ticket_movie_controller.dart';
import 'package:fuodz/tickets/ui/ticket_movies/ticket_movie_view.dart';
import 'package:fuodz/tickets/ui/ticket_selection/ticket_selection_binding.dart';
import 'package:get/get.dart';
import 'package:fuodz/tickets/models/ticket_category_model.dart';
import '../../../constants/app_text_styles.dart';
import '../categories/ticket_category_view.dart';
import '../ticket_detail/ticket_detail_view.dart';

class TicketDashboardView extends StatelessWidget {
  static Route<dynamic> route() => MaterialPageRoute(
        builder: (context) => TicketDashboardView(),
      );

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
        backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
      backgroundColor: PaintColor.appBarColor,
        automaticallyImplyLeading: true,
        title: Text(
          "Home",
          style: TextStyle(
            fontSize: 20,
            color: Theme.of(context).textTheme.bodyMedium!.color,
          ),
        ),
        centerTitle: true,
      ),
      body: GetBuilder<TicketDashboardController>(
          init: TicketDashboardController(),
          builder: (logic) {
            // if (logic.apiCallStatus == ApiCallStatus.loading) {
            //   return Center(child: getLoadingIndicator(msg: 'Loading Data'));
            // }
            // else
            // if (logic.apiCallStatus == ApiCallStatus.error) {
            //   return Center(child: getLoadingIndicator(msg: 'Please Try Again'));
            // } else {
            return SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  _buildCategoriesSection(context, logic),
                  Divider(),
                  _buildPopularMoviesSection(context, logic),
                  Divider(),
                  _buildNewMoviesSection(context, logic),
                  Divider(),
                ],
              ),
            );
          }
          // },
          ),
    );
  }

  Widget _buildCategoriesSection(
      BuildContext context, TicketDashboardController logic) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Categories",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () {
                  Get.to(()=>TicketCategoryView());
                },
                child: Text(
                  "See All",
                  style: TextStyle(
                    color: PaintColor.textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        GetBuilder<CategoryController>(
          init: CategoryController(),
          builder: (controller) {
            if (controller.categoriesDetail.value.data == null) {
              return Center(child: CircularProgressIndicator());
            } else {
              final data = controller.categoriesDetail.value.data!;
              if (data.isEmpty) {
                return Text("No data available");
              }
              return Container(
                width: double.infinity,
                height: 200,
                child: GridView.builder(
                  scrollDirection: Axis.horizontal,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                  ),
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final category = data[index];
                    return GestureDetector(
                      onTap: () {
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
        ),
      ],
    );
  }



  Widget _buildPopularMoviesSection(
      BuildContext context, TicketDashboardController logic) {
    double width = MediaQuery.of(context).size.width;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Popular Movies",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ), 
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.all(0),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.45,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: logic.popularMovies?.length,
              itemBuilder: (context, index) {
                final movie = logic.popularMovies![index];
                return Column(
                  children: <Widget>[
                    CutCard(
                      painter: SquareCard(),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Container(
                          height: 200,
                          width: width > 1024
                              ? width * 0.15
                              : width > 700
                                  ? width * 0.2
                                  : width * 0.45,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: NetworkImage(movie.image),
                              fit: BoxFit.cover,
                            ),
                          ), 
                                         
                        ),
                      ),
                    ),
                    Text(
                      movie.name,
                      style: AppTextStyle.head1TextStyle(context),
                    ),
                    Padding(
                      padding:
                          const EdgeInsets.only( left: 10, right: 10),
                      child: Center(
                        child: SuperButton(
                          title: 'Watch',
                          onPressed: () {
                            Get.to(
                              () => TicketDetailScreen(movie: movie),
                              binding: TicketDetailBinding(),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                );
              
              
              
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNewMoviesSection(
      BuildContext context, TicketDashboardController logic) {
    double width = MediaQuery.of(context).size.width;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "New Movies",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              // TextButton(
              //   onPressed: () {
          
              //   },
              //   child: Text(
              //     "See All",
              //     style: TextStyle(
              //       color: PaintColor.textColor,
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.all(0),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.45,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: logic.movies?.length ?? 0,
              itemBuilder: (context, index) {
                final movie = logic.movies![index];
                return Column(
                  children: <Widget>[
                    CutCard(
                      painter: SquareCard(),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Container(
                              height: 200,
                              width: width > 1024
                                  ? width * 0.15
                                  : width > 700
                                      ? width * 0.2
                                      : width * 0.45,
                              decoration: BoxDecoration(
                                // color: Theme.of(context).cardColor,
                                image: DecorationImage(
                                  image: NetworkImage(movie.image),
                                  fit: BoxFit.cover,
                                ),
                              ), 
                            ),
                            Padding(
                                padding: EdgeInsets.all(10),
                                child: Center(
                                  child: Text(
                                    movie.name,
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyMedium!
                                            .color),
                                  ),
                                ),
                              ),
                          
                          
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 10, right: 10,top: 10),
                      child: Center(
                        child: SuperButton(
                          title: 'Watch',
                          onPressed: () {
                            Get.to(
                              () => TicketDetailScreen(movie: movie),
                              binding: TicketSelectionBinding(),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class CategoryTile extends StatelessWidget {
  final Data category;

  const CategoryTile({Key? key, required this.category}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CutCard(
        painter: SquareCard(),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Image.network(
                  category.photo!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
              // Display the text
              Container(
                color: Colors.black45, // Adding background color for text
                padding: EdgeInsets.all(8.0),
                child: Text(
                  category.name!,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16.0,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}


// class CategoryTile extends StatelessWidget {
//   final Data category;

//   const CategoryTile({Key? key, required this.category}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: EdgeInsets.symmetric(horizontal: 8.0),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.zero,
//         image: DecorationImage(
//           image: NetworkImage(category.photo!),
//           fit: BoxFit.cover,
//         ),
//       ),
//       child: Center(
//         child: Text(
//           category.name!,
//           style: TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.bold,
//             fontSize: 16.0,
//             backgroundColor: Colors.black45,
//           ),
//         ),
//       ),
//     );
//   }
// }


