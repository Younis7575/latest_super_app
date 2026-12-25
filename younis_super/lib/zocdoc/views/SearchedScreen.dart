import 'dart:convert';
import 'package:fuodz/client/views/pages/profile/gifpath.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/zocdoc/en.dart';
import 'package:fuodz/zocdoc/modals/SearchDoctorClass.dart';
import 'package:fuodz/zocdoc/modals/SpecialityClass.dart';
import 'package:fuodz/zocdoc/views/DetailsPage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

import '../../constants/app_text_styles.dart';

class SearchedScreen extends StatefulWidget {
  String keyword;

  SearchedScreen(this.keyword);

  @override
  _SearchedScreenState createState() => _SearchedScreenState();
}

class _SearchedScreenState extends State<SearchedScreen> {
  bool isSearching = false;
  bool isLoading = false;
  bool isErrorInLoading = false;
  SearchDoctorClass? searchDoctorClass;
  List<DoctorData> _newData = [];
  String nextUrl = "";
  bool isLoadingMore = false;
  String searchKeyword = "";
  ScrollController _scrollController = ScrollController();
  TextEditingController _textController = TextEditingController();
  SpecialityClass? specialityClass;
  List<String> departmentList = [];

  @override
  void initState() {
     
    super.initState();
    _onChanged(widget.keyword);
    _textController.text = widget.keyword;
    searchKeyword = widget.keyword;
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        //print("Loadmore");
        _loadMoreFunc();
      }
    });
  }

  @override
  void dispose() {
    
    super.dispose();
    _scrollController.dispose();
  }

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      body: Stack(
        children: [
          isErrorInLoading
              ? Container( 
                  child: Center(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded,
                            size: 100, color: Theme.of(context).primaryColor),
                        SizedBox(
                          height: 20,
                        ),
                        Text(
                          UNABLE_TO_LOAD_DATA_FORM_SERVER,
                          style: AppTextStyle.head2TextStyle(context),
                        )
                      ],
                    ),
                  ),
                )
              :  
                  SingleChildScrollView(
                      controller: _scrollController,
                      child: isLoading
                          ? Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation(
                                    Theme.of(context).hintColor),
                              ),
                            )
                          : Column(
                              children: [
                                header(),
                                upCommingAppointments(),
                                isLoadingMore
                                    ? Padding(
                                        padding: const EdgeInsets.all(20.0),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                            SizedBox(
                                              width: 5,
                                            ),
                                            Text("Loading..."),
                                          ],
                                        ),
                                      )
                                    : Container()
                              ],
                            ),
                    ),
              
          header(),
        ],
      ),
    );
  }

  Widget upCommingAppointments() {
    return Container(
      margin: EdgeInsets.fromLTRB(16, 0, 16, 5),
      child: ListView.builder(
        itemCount: _newData.length,
        shrinkWrap: true,
        padding: EdgeInsets.all(0),
        physics: ClampingScrollPhysics(),
        itemBuilder: (context, index) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              appointmentListWidget(
                _newData[index].image,
                _newData[index].name,
                _newData[index].departmentName.toString(),
                _newData[index].address,
                _newData[index].id,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget appointmentListWidget(img, name, department, address, id) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DetailsPage(id.toString())),
        );
      },
      child: Container(
       
        margin: EdgeInsets.fromLTRB(0, 0, 0, 10),
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: WHITE,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 10,
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: AppTextStyle.head2TextStyle(context),
                        ),
                        Text(
                          department,
                          style: AppTextStyle.head2TextStyle(context),
                        ),
                      ],
                    ),
                  ),
                  // SizedBox(height: 10,),
                  Container(
                    child: Text(
                      address.toString(),
                      style: AppTextStyle.head2TextStyle(context),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 10,
            ),
          ],
        ),
      ),
    );
  }

  Widget header() {
    return Stack(
      children: [
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Column(
              children: [
                Row(
                  //crossAxisAlignment: CrossAxisAlignment.baseline,
                  children: [
                    Text(
                      "$SEARCH",
                      style: AppTextStyle.head1TextStyle(context),
                    ),
                    Text(
                      HERE,
                      style: AppTextStyle.head1TextStyle(context),
                    ),
                  ],
                ),
                SizedBox(
                  height: 10,
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomPaint( 
      painter: CustomSuperForm(),
                        child: TextField(
                          controller: _textController,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                              contentPadding: EdgeInsets.all(10),
                              border: InputBorder.none,
                              hintText: SEARCH_DOCTOR_BY_NAME,
                              hintStyle: AppTextStyle.head7TextStyle(context),
                              suffixIcon: Container(
                                height: 20,
                                width: 20,
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(13),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 1.5,
                                      valueColor: isLoading
                                          ? AlwaysStoppedAnimation(
                                              Theme.of(context).hintColor)
                                          : AlwaysStoppedAnimation(
                                              Colors.transparent),
                                    ),
                                  ),
                                ),
                              ), 
                              ),
                        
                        
                        
                          onChanged: (val) {},
                          onSubmitted: (val) {
                            setState(() {
                              searchKeyword = val;
                              _onSubmit(val);
                            });
                          },
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    InkWell(
                      onTap: () {
                        _onSubmit(_textController.text);
                        //Navigator.push(context, MaterialPageRoute(builder: (context) => SearchedScreen(_textController.text)));
                      },
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                        border: Border.all(
                         width: 1,
                         color: PaintColor.PaintNeon,
                        ),
                            color: Colors.transparent),
                        child: Center(child: 
                         Image.asset(
                          gifpath.search1,
                          height: 30,
                          width: 25,
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? Theme.of(context).primaryColor
                                  : AppColor.shimmerBaseColor,
                        )
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ],
    );
  }

  _onChanged(String value) async {
    if (value.length == 0) {
      setState(() {
        _newData.clear();
        isErrorInLoading = false;
        isSearching = false;
        print("length 0");
        print(_newData);
      });
    } else {
      setState(() {
        isLoading = true;
        isSearching = true;
      });
      final response =
          await get(Uri.parse("$SERVER_ADDRESS/searchdoctor?term=$value"))
              .catchError((e) {
        setState(() {
          isLoading = false;
          isErrorInLoading = true;
        });
      });
      try {
        if (response.statusCode == 200) {
          final jsonResponse = jsonDecode(response.body);
          searchDoctorClass = SearchDoctorClass.fromJson(jsonResponse);
          //print([0].name);
          setState(() {
            _newData.clear();
            //print(searchDoctorClass.data.doctorData);
            _newData.addAll(searchDoctorClass!.data!.doctorData!);
            nextUrl = searchDoctorClass!.data!.links!.last.url!;
            print(nextUrl);
            isLoading = false;
          });
        }
      } catch (e) {
        setState(() {
          isLoading = false;
          isErrorInLoading = true;
        });
      }
    }
  }

  _loadMoreFunc() async {
    setState(() {
      isLoadingMore = true;
    });
    print(searchKeyword);
    final response = await get(Uri.parse("$nextUrl&term=$searchKeyword"));
    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      searchDoctorClass = SearchDoctorClass.fromJson(jsonResponse);
      //print([0].name);
      setState(() {
        //print(searchDoctorClass.data.doctorData);
        _newData.addAll(searchDoctorClass!.data!.doctorData!);
        isLoadingMore = false;
        nextUrl = searchDoctorClass!.data!.links!.last.url!;
        print(nextUrl);
      });
    }
  }

  _onSubmit(String value) async {
    if (value.length == 0) {
      setState(() {
        _newData.clear();

        isSearching = false;
        print("length 0");
        print(_newData);
      });
    } else {
      setState(() {
        isLoading = true;
        isSearching = true;
      });
      final response =
          await get(Uri.parse("$SERVER_ADDRESS/searchdoctor?term=$value"));
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        searchDoctorClass = SearchDoctorClass.fromJson(jsonResponse);
        //print([0].name);
        setState(() {
          _newData.clear();
          _newData.addAll(searchDoctorClass!.data!.doctorData!);
          nextUrl = searchDoctorClass!.data!.links!.last.url!;
          print(nextUrl);
          isLoading = false;
        });
      }
    }
  }
}
