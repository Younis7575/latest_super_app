import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/weather/model/location_search.dart';
import 'package:fuodz/weather/provider/weather_provider.dart';
import 'package:fuodz/weather/utils/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';
import 'package:fuodz/weather/translations/locale_keys.g.dart';

class LocationManage extends StatefulWidget {
  const LocationManage({Key? key}) : super(key: key);

  @override
  _LocationManageState createState() => _LocationManageState();
}

class _LocationManageState extends State<LocationManage> {
  late double width, height;
  List<LocationSuggestion> savedLocationList = [];
  bool isSelectionMode = false;
  List<int> idList = [];
  int count = 0;
  LocationSuggestion? fav;

  @override
  initState() {
    WeatherController provider = Get.find<WeatherController>();
    setState(() {
      savedLocationList = provider.getSavedList();
    });
    getFavLocation();
    super.initState();
  }

  // normal app bar
  Widget normalAppBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            IconButton(
              splashRadius: 24,
              icon: const Icon(Icons.arrow_back_ios_rounded),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            Text(
              LocaleKeys.manageLocations.tr,
              style: TextStyle(fontSize: width / 3.4),
            ),
          ],
        ),
        Row(
          children: [
            //IconButton(icon: const Icon(Icons.add),splashRadius: 24,onPressed: (){},),
            IconButton(
              icon: const Icon(Icons.edit),
              splashRadius: 24,
              onPressed: () {
                setState(() {
                  isSelectionMode = true;
                });
              },
            ),
          ],
        )
      ],
    );
  }

  // app bar edit mode
  Widget selectionAppBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        IconButton(
          icon: const Icon(Icons.clear),
          splashRadius: 24,
          onPressed: () {
            //selectedFlag.updateAll((key, value) => false);
            idList.clear();
            setState(() {
              isSelectionMode = false;
              count = 0;
            });
          },
        ),
        Text('$count ${LocaleKeys.itemsSelected.tr}',
            style: TextStyle(fontSize: width / 3.4)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width / 6.7;
    height = MediaQuery.of(context).size.height / 14;
    return Scaffold(
      backgroundColor: kLightBackground,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: height * 0.7, bottom: 0.5 * height),
            child: isSelectionMode ? selectionAppBar() : normalAppBar(),
          ),
          savedLocationList.isNotEmpty
              ? Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemBuilder: (builder, index) {
                      LocationSuggestion data =
                          savedLocationList.elementAt(index);
                      bool isSelected =
                          idList.contains(savedLocationList[index].id);
                      return Container(
                          margin: EdgeInsets.only(
                              left: 4, right: 4, bottom: height * 0.2),
                          decoration: BoxDecoration(
                            color: kLightCardBackground,
                            borderRadius:
                                const BorderRadius.all(Radius.circular(16)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                spreadRadius: 1,
                                blurRadius: 5,
                                offset: const Offset(
                                    0, 1), // changes position of shadow
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.only(
                                top: 8, bottom: 8, left: 16, right: 12),
                            onLongPress: () => onLongPress(index),
                            onTap: () => onTap(index),
                            title: Text(
                              "${savedLocationList[index].name}",
                              style: TextStyle(fontSize: width / 3.5),
                            ),
                            subtitle: Text(
                                "${savedLocationList[index].region}${savedLocationList[index].region == '' ? '' : ' '}${savedLocationList[index].country}",
                                style: TextStyle(fontSize: width / 4.3)),
                            leading: _buildSelectIcon(isSelected),
                            trailing: isSelectionMode
                                ? null
                                : IconButton(
                                    icon: Icon(
                                      data.id == (fav != null ? fav?.id : 0)
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                    ),
                                    onPressed: () {
                                      addFav(data);
                                    },
                                  ),
                          ));
                    },
                    itemCount: savedLocationList.length,
                  ),
                )
              : Expanded(
                  child: Center(
                  child: Text(
                    LocaleKeys.noLocations.tr,
                    style: TextStyle(fontSize: width / 4.0),
                  ),
                )),
        ],
      ),
      floatingActionButton: _buildSelectAllButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  // add location to favorite
  addFav(LocationSuggestion loc) async {
    if (loc.id == (fav != null ? fav?.id : 0)) {
    } else {
      setState(() {
        fav = loc;
      });
      String location = jsonEncode(loc);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString('FAV_LOCATION', location);
      WeatherController provider = Get.find<WeatherController>();
      provider.getLocationList(context, false);
    }
  }

  // get favorite location
  getFavLocation() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? stringValue = prefs.getString('FAV_LOCATION');

    if (stringValue != null) {
      Map<String, dynamic> json = jsonDecode(stringValue);
      setState(() {
        fav = LocationSuggestion.fromJson(json);
      });
    }
  }

  void onTap(int index) {
    if (isSelectionMode) {
      setState(() {
        if (idList.contains(savedLocationList[index].id)) {
          idList.remove(savedLocationList[index].id);
          count--;
        } else {
          idList.add(savedLocationList[index].id ?? 0);
          count++;
        }
      });
    } else {
      // Open Detail Page
    }
  }

  void onLongPress(int index) {
    setState(() {
      isSelectionMode = true;
      if (idList.contains(savedLocationList[index].id)) {
        idList.remove(savedLocationList[index].id);
        count--;
      } else {
        idList.add(savedLocationList[index].id ?? 0);
        count++;
      }
    });
  }

  // selection check icon button
  Widget? _buildSelectIcon(bool isSelected) {
    if (isSelectionMode) {
      return Container(
        height: double.infinity,
        child: Icon(
          isSelected
              ? CupertinoIcons.check_mark_circled_solid
              : CupertinoIcons.circle,
          color: isSelected ? kAccentBlue : Colors.grey,
        ),
      );
    } else {
      return null;
    }
  }

  // floating delete button
  Widget? _buildSelectAllButton() {
    if (isSelectionMode) {
      return FloatingActionButton(
        backgroundColor: kAccentBlue,
        onPressed: () {
          delete();
        }, //delete,
        //child: Icon(isFalseAvailable ? Icons.done_all : Icons.remove_done,
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      );
    } else {
      return null;
    }
  }

  // remove favorite
  removeFave() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.remove('FAV_LOCATION');
  }

  // delete saved locations
  void delete() {
    idList.forEach((id) {
      savedLocationList.removeWhere((loc) => loc.id == id);
      if (id == fav?.id) {
        removeFave();
      }
    });

    saveLocation();
    WeatherController provider = Get.find<WeatherController>();
    provider.getLocationList(context, true);
    setState(() {
      isSelectionMode = false;
      count = 0;
      idList.clear();
    });
  }

  // save locations
  saveLocation() async {
    String location = jsonEncode(savedLocationList);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('LOCATION_LIST', location);
  }
}
