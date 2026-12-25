import 'package:flutter/material.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart'; 
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'ticket_movie_controller.dart';

class TicketMoviesView extends StatefulWidget {
  final String id;
  TicketMoviesView({required this.id});

  @override
  State<TicketMoviesView> createState() => _TicketMoviesViewState();
}

class _TicketMoviesViewState extends State<TicketMoviesView> {
  late TicketMoviesController subcontroller;

  @override
  void initState() {
    super.initState();
    subcontroller = Get.put(TicketMoviesController());
    fetchData();
  }

  void fetchData() async {
    await subcontroller.fetchTecketMovie(widget.id);
  }

 @override
Widget build(BuildContext context) {
  return Scaffold(
   backgroundColor: PaintColor.bgColor,
    appBar: AppBar(
     backgroundColor: PaintColor.appBarColor,
      title: Text(
        'Movies List',
        style: TextStyle(
            color: Theme.of(context).textTheme.bodyMedium!.color),
      ),
    ),
    body: Obx(() {
      if (subcontroller.isLoading.value) {
        return Center(child: CircularProgressIndicator());
      }

      if (subcontroller.subcategoriesDetail.value.data == null ||
          subcontroller.subcategoriesDetail.value.data!.isEmpty) {
        return Center(child: Text('No data available'));
      }

      return ListView.builder(
        itemCount: subcontroller.subcategoriesDetail.value.data!.length,
        itemBuilder: (context, index) {
          var movie = subcontroller.subcategoriesDetail.value.data![index];
          return Padding(
            padding: const EdgeInsets.only(left: 15,right: 15,bottom: 7,top: 7),
            child: CustomOutline(
              child: Card(
                color: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                // margin: const EdgeInsets.all(8.0),
                child: ListTile(
                  leading: movie.image != null
                      ? Image.network(
                    '${Api.webURL}/assets/uploads/movies/${movie.image}',
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  )
                      : Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(Icons.image, color: Colors.white),
                  ),
                  title: Text(
                    movie.name ?? '',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Duration: ${movie.duration ?? ''}',
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Room: ${movie.room ?? ''}',
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )

              // Card(
              //   color: Colors.transparent,
              //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
              //   margin: EdgeInsets.all(8.0),
              //   child: ListTile(
              //     leading: movie.image != null
              //         ? Image.network(
              //             '${Api.webURL}/assets/uploads/movies/' +
              //                 '${movie.image}',
              //           )
              //         : Container(
              //             width: 50,
              //             height: 50,
              //             color: Colors.grey,
              //             child: Icon(Icons.image, color: Colors.white),
              //           ),
              //
              //
              //
              //     title: Text(
              //       movie.name ?? '',
              //       style: TextStyle(
              //           color: Theme.of(context).textTheme.bodyMedium!.color),
              //     ),
              //     subtitle: Column(
              //       crossAxisAlignment: CrossAxisAlignment.start,
              //       children: [
              //         Text('Duration: ${movie.duration ?? ''}',
              //             style: TextStyle(
              //                 color: Theme.of(context)
              //                     .textTheme
              //                     .bodyMedium!
              //                     .color)),
              //         Text('Room: ${movie.room ?? ''}',
              //             style: TextStyle(
              //                 color: Theme.of(context)
              //                     .textTheme
              //                     .bodyMedium!
              //                     .color)),
              //       ],
              //     ),
              //   ),
              // ),
            ),
          );
        },
      );
    }),
  );
}



}
