import 'package:fuodz/utils/safe.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart'; // Correct import
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fuodz/client/models/vendor_type.dart';

class SearchDashboardScreen extends StatefulWidget {
  const SearchDashboardScreen(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;
  @override
  State<SearchDashboardScreen> createState() => _SearchDashboardScreenState();
}

class _SearchDashboardScreenState extends State<SearchDashboardScreen> {
  final SearchDashboardController searchController =
      Get.put(SearchDashboardController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Search Engine',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: CustomPaint(
              painter: CustomSuperForm(),
              child: TextField(
                controller: searchController.searchTextController,
                decoration: InputDecoration(
                  labelText: 'Search',
                  labelStyle: TextStyle(color: Colors.white),
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    icon: Icon(Icons.search),
                    onPressed: () {
                      if (searchController
                          .searchTextController.text.isNotEmpty) {
                        searchController.fetchSearchResults(
                          searchController.searchTextController.text,
                        );
                      }
                    },
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (searchController.isLoading.value) {
                return Center(child: CircularProgressIndicator());
              } else if (searchController.searchResults.isEmpty) {
                return Center(child: Text('No results found.',style: TextStyle(color: Colors.white),));
              } else {
                return ListView.builder(
                  itemCount: searchController.searchResults.length,
                  itemBuilder: (context, index) {
                    final result = searchController.searchResults[index];
                    return ListTile(
                      title: Text(Safe.str(result['title']),style: TextStyle(color: Colors.white),),
                      subtitle: Text(Safe.str(result['snippet']),style: TextStyle(color: Colors.white),),
                      onTap: () {
                        Get.to(
                          () => WebViewPage(
                            pageId: result['pageid'].toString(),
                          ),
                        );
                      },
                    );
                  },
                );
              }
            }),
          ),
        ],
      ),
    );
  }
}

class SearchDashboardController extends GetxController {
  final TextEditingController searchTextController = TextEditingController();
  var searchResults = [].obs;
  var isLoading = false.obs;

  // Wikipedia API endpoint
  final String _apiUrl =
      "https://en.wikipedia.org/w/api.php?action=query&format=json&list=search&srsearch=";

  // Function to fetch search results
  Future<void> fetchSearchResults(String query) async {
    isLoading.value = true;
    final response = await http.get(Uri.parse(_apiUrl + query));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      searchResults.value = data['query']['search'];
    } else {
      throw Exception('Failed to load search results');
    }
    isLoading.value = false;
  }
}

class WebViewPage extends StatelessWidget {
  final String pageId;

  WebViewPage({required this.pageId});

  @override
  Widget build(BuildContext context) {
    final String pageUrl = "https://en.wikipedia.org/?curid=$pageId";
    return Scaffold(
       backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
         backgroundColor: PaintColor.appBarColor,
        title: Text('Wikipedia Page',style: TextStyle(color: Colors.white),),
      ),
      body: InAppWebView(
        // Use InAppWebView instead of WebView
        initialUrlRequest: URLRequest(url: WebUri(pageUrl)),
        initialOptions: InAppWebViewGroupOptions(
          crossPlatform: InAppWebViewOptions(
            javaScriptEnabled: true, // Enable JavaScript
          ),
        ),
      ),
    );
  }
}
