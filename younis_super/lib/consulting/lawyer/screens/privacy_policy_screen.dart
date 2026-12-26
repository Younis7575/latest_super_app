import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 

import 'package:get/get.dart';
import 'package:fuodz/consulting/config/app_font.dart';
import '../../api_services/get_service.dart';
import '../../api_services/urls.dart';
import '../controllers/content_pages_controller.dart';
import '../repositories/content_pages_repo.dart';
import '../../widgets/appbar_widget.dart';

class LawyerPrivacyPolicyScreen extends StatefulWidget {
  const LawyerPrivacyPolicyScreen({super.key, this.page = 'privacy', this.title = 'Privacy Policy'});

  /// Which text of the admin panel (Pages) is shown.
  final String page;
  final String title;

  @override
  State<LawyerPrivacyPolicyScreen> createState() => _LawyerPrivacyPolicyScreenState();
}

class _LawyerPrivacyPolicyScreenState extends State<LawyerPrivacyPolicyScreen> {
  final logic = Get.put(GetContentPagesController());
  @override
  void initState() {
    super.initState();
    // Not the text of the page that was open before.
    logic.getContentPagesLoader = false;
    getMethod(
        context, "$contentPagesURL/${widget.page}", null, false, getContentPagesRepo);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GetContentPagesController>(
        builder: (getContentPagesController) {
      return Scaffold( 
         backgroundColor: PaintColor.bgColor,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: AppBarWidget(
            leadingIcon: Icons.arrow_left,
            leadingOnTap: () {
              Get.back();
            },
            richTextSpan:   TextSpan(
              text: widget.title,
              style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,fontSize: 16),
              children: <TextSpan>[],
            ),
          ),
        ),
        body: 
        getContentPagesController.getContentPagesLoader
            ?  
                SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Html(
                              data: getContentPagesController
                                  .getContentPagesModel.data!.description,
                              style: {
                                "body": Style(
                                  color: Theme.of(context).textTheme.bodyMedium!.color,
                                  fontFamily: AppFont.primaryFontFamily,
                                ),
                              })
                        ],
                      ),
                    ),
                  )
            
            :    
                Center(
                    child: CircularProgressIndicator(
                      color: AppColor.primaryColor,
                    ),
               
            ),
      
      
      );
    });
  }
}
