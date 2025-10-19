
import 'package:flutter/material.dart';
import 'package:vestimate/components/text.dart';
import 'package:vestimate/provider/theme_provider.dart';

Future<void> showSimpleAlert(BuildContext context, {String? title, String? content, Widget? icon})async{

  await showDialog(
    context: context,
    builder: (_) => AlertDialog(

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(
          color: Colors.deepPurple
        )
      ),

      scrollable: true,
      backgroundColor: getThemeProvider(context).themeMap['alertDialogColor'],
      icon: icon,
      title: HeaderText(title ?? '', textAlignment: TextAlign.center),
      content: CustomText(
        content ?? '' ,
        fontSize: 14,
        textAlignment: TextAlign.center,
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child:const CustomText(
              'Close',
              textColor: Colors.deepPurple,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            )
        )
      ],
    )
  );

}


Future<void> showTwoDecisionAlert(BuildContext context, {String? title, String? contentText, String? doButtonText, required Function() doOnTap}) async {

  await showDialog(
      context: context,
      builder: (cxt) => AlertDialog(
        scrollable: true,
        backgroundColor: getThemeProvider(context).themeMap['alertDialogColor'],
        title: HeaderText(title ?? '', fontSize: 18),
        content: CustomText(
          contentText ?? '',
          fontSize: 14,
        ),

        actions: [
          //delete all alert-button
          TextButton(
              onPressed: doOnTap,
              child: CustomText(
                doButtonText ?? 'Okay',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                textColor: Colors.redAccent,
              )
          ),

          //cancel button
          TextButton(
              onPressed: () => Navigator.pop(cxt),
              child: const CustomText(
                'Cancel',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                textColor: Colors.deepPurple,
              )
          )
        ],
      )
  );


}