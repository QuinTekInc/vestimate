
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vestimate/model/model_util.dart';

class ThemeProvider with ChangeNotifier{

  bool inDarkMode = false;

  Map<String, Color> themeMap = lightThemeMap;

  ThemeProvider() {
    loadTheme();
  }

  void loadTheme() async {
    String themeString = await ModelUtil.loadTheme();
    themeMap = themeString == 'light' ? lightThemeMap : darkThemeMap;
    inDarkMode = themeString == 'dark';
    notifyListeners();
  }

  void changeTheme(bool enableDarkMode){
    String themeString;

    inDarkMode = enableDarkMode;

    if(enableDarkMode){

      themeString = 'dark';
      themeMap = darkThemeMap;

    }else{
      themeString = 'light';
      themeMap = lightThemeMap;
    }


    ModelUtil.saveTheme(themeString);
    notifyListeners();
  }

}

ThemeProvider getThemeProvider(BuildContext context) => Provider.of<ThemeProvider>(context);

IconThemeData appBarIconThemeData(BuildContext context) => IconThemeData(
  color: getThemeProvider(context).themeMap['primaryTextColor']
);

//define the custom theme colors here
final Map<String, Color> lightThemeMap = {
  'scaffoldBackgroundColor': Colors.grey.shade200,
  'appBarColor': Colors.grey.shade50,
  'primaryTextColor': Colors.black87,
  'cardColor': Colors.grey.shade100,
  'alertDialogColor': Colors.white,
  'modalSheetColor': Colors.grey.shade200,
  'estimateItemChecked': Colors.deepPurple.shade100,
};


final Map<String, Color> darkThemeMap = {
  'scaffoldBackgroundColor': Colors.black,
  'appBarColor': Colors.white10,
  'primaryTextColor': Colors.white70,
  'cardColor': Colors.white12,
  'alertDialogColor': Colors.black26.withOpacity(0.9),
  'modalSheetColor': Colors.black26.withOpacity(0.9),
  'estimateItemChecked': Colors.deepPurple.shade300,
};
