import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:ui';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'App_content.dart';
import 'Colors.dart';
import 'fontfameli_model.dart';

loader(){
  return Center(child: CircularProgressIndicator(color: SuperLook.green));
}

blurTitle({required String title, context}){
  return ClipPath(clipper: const CutCardClipper(cut: 16), child: Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      decoration: ShapeDecoration(color: Colors.black.withOpacity(0.45), shape: CutBorder(cut: 16)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Text(title, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.white, fontSize: 12, fontFamily: FontFamily.europaBold)),
      ),
    ));
}

blurRating({required String rating, required Color color, context}){
  return ClipPath(clipper: const CutCardClipper(cut: 16), child: Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      decoration: ShapeDecoration(color: Colors.black.withOpacity(0.45), shape: CutBorder(cut: 16)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(0, 0, 3, 0),
              child: Image.asset(Appcontent.star1, height: 16),
            ),
            Text(rating, style:   TextStyle(fontFamily: FontFamily.europaWoff, color: Colors.white)),
          ],
        ),
      ),
    ));
}