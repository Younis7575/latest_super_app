//create statless widget

import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/vendor/widgets/buttons/custom_button.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:quill_html_editor/quill_html_editor.dart';
import 'package:velocity_x/velocity_x.dart';

class CustomTextEditorPage extends StatefulWidget {
  CustomTextEditorPage({
    required this.title,
    this.content,
    Key? key,
  }) : super(key: key);
  final String? content;
  final String title;

  @override
  State<CustomTextEditorPage> createState() => _CustomTextEditorPageState();
}

class _CustomTextEditorPageState extends State<CustomTextEditorPage> {
  final QuillEditorController quillEditorController = QuillEditorController();

  @override
  Widget build(BuildContext context) {
    //

    //
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        
        title: Text(
          widget.title,
          style: TextStyle(color: AppColor.shimmerBaseColor),
        ),
        automaticallyImplyLeading: true,
        backgroundColor: PaintColor.appBarColor,
      ),
      body: VStack(
        [
          ToolBar(
            toolBarColor: Colors.white,
            activeIconColor: Colors.green,
            padding: const EdgeInsets.all(8),
            iconSize: 20,
            controller: quillEditorController,
            customButtons: [
              InkWell(
                  onTap: () {},
                  child: const Icon(
                    Icons.favorite,
                    color: Colors.red,
                  )),
              InkWell(
                  onTap: () {},
                  child: const Icon(
                    Icons.add_circle,
                    color: Colors.red,
                  )),
            ],
          ),
          Flexible(
            fit: FlexFit.tight,
            child: QuillHtmlEditor(
              backgroundColor: Theme.of(context).cardColor,
              text: widget.content,
              hintText: "",
              textStyle: TextStyle(color: AppColor.shimmerBaseColor),
              controller: quillEditorController,
              isEnabled: true,
              minHeight: 400,
              hintTextAlign: TextAlign.start,
              padding: const EdgeInsets.only(left: 10, top: 5),
              hintTextPadding: EdgeInsets.zero,
            ),
          ),
          UiSpacer.vSpace(),
          //done button
          CustomButton(
            title: "Done".tr(),
            onPressed: () async {
              FocusScope.of(context).unfocus();
              FocusScope.of(context).requestFocus(new FocusNode());

              String htmlContent = await quillEditorController.getText();
              context.pop(htmlContent);
            },
          ).wFull(context).safeArea(top: false),
        ],
      ).p20(),
    );
  }
}
