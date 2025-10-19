
// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vestimate/provider/theme_provider.dart';
import 'package:vestimate/provider/estimates_provider.dart';

class CustomText extends StatelessWidget {

  final String text;
  final Color? textColor;
  final double fontSize;
  final EdgeInsets padding;
  final TextAlign textAlignment;
  final FontWeight fontWeight;
  final FontStyle fontStyle;
  final int? maxLines;
  

  const CustomText(this.text, {
    super.key,
    this.textColor,
    this.fontSize = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 8),
    this.textAlignment = TextAlign.left,
    this.fontWeight = FontWeight.normal,
    this.fontStyle = FontStyle.normal,
    this.maxLines
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Text(  
        text,  
        textAlign: textAlignment,
        maxLines: maxLines,
        style: TextStyle(  
          color: textColor ?? getThemeProvider(context).themeMap['primaryTextColor'],
          fontSize: fontSize + Provider.of<EstimatesProvider>(context).fontSizeIncrementFactor,
          fontWeight: fontWeight,
          fontStyle: fontStyle,
          fontFamily: "Poppins"
        )
      ),
    );
  }
}


CustomText HeaderText(String text, {
  double fontSize = 20, 
  Color? textColor,
  TextAlign textAlignment = TextAlign.left
}) => CustomText(
  text,  
  textColor: textColor,
  fontWeight: FontWeight.bold,
  fontSize: fontSize,
  textAlignment: textAlignment,
);



//todo: custom textfield
class CustomTextField extends StatelessWidget {

  final TextEditingController controller;
  final TextInputType keyboardType;
  final String? hintText;
  final IconData? leadingIcon;
  final Function(String)? onChanged;
  final Widget? suffix;
  final int maxLines;
  final bool obscureText;
  final bool useLabel;
  final Color? fillColor;

  const CustomTextField({
    super.key,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.hintText,
    this.leadingIcon,
    this.onChanged,
    this.maxLines = 1,
    this.suffix,
    this.obscureText = false,
    this.useLabel = false,
    this.fillColor
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),

      child: TextField( 
         
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,

        maxLines: maxLines,
        obscureText: obscureText,

        style: TextStyle(
          color: getThemeProvider(context).themeMap['primaryTextColor']
        ),
        
        decoration: InputDecoration(

          border: OutlineInputBorder(  
            borderSide: const BorderSide(),
            borderRadius: BorderRadius.circular(12),
          ),

          focusedBorder: OutlineInputBorder(  
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Colors.deepPurple
            )
          ),

          hintText: useLabel ? null : hintText,
          hintStyle: const TextStyle(
            fontFamily: "Poppins"
          ),

          filled: true,
          fillColor: fillColor ?? getThemeProvider(context).themeMap['cardColor'],

          prefixIcon: leadingIcon == null ? null : Icon(leadingIcon),
          suffix: suffix,
          
          label: (!useLabel || hintText == null) ? null : CustomText(hintText!, fontSize: 15,),
                  
        ),
      ),
    );
  }
}


//todo: build a text area.
class CustomTextArea extends StatelessWidget{

  final TextEditingController controller;
  final String? hintText;

  const CustomTextArea({
    super.key,
    required this.controller,
    this.hintText,
  });


  @override
  Widget build(BuildContext context) {
    
    return CustomTextField(
      controller: controller,
      maxLines: 4,
      hintText: hintText,
      useLabel: false,
    );
  }


}