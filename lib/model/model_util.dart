import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vestimate/model/models.dart';

class ModelUtil{

  static const String estimateSharedKey = "ESTIMATES";
  static const String firmDetailSharedKey = "FIRMDETAIL";
  static const String fontIncrementFactorSharedKey ="FONT_INCREMENT_FACTOR";
  static const String openPdfSharedKey = "OPEN_PDF_ ON_SAVE";
  static const String themeSharedKey = 'THEME';

  static FirmDetail placeholderFirmDetail =  FirmDetail(
    firmName: 'VEst Application', 
    alias: 'The simple program that helps with writing out item estimates',
    address: 'No address', 
    phoneNumber: 'No phone',
    email: 'NaN'
  );

  static Future<List<Estimate>> getEstimates()async{

    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();  

    if(!sharedPreferences.containsKey(estimateSharedKey)){
      sharedPreferences.setStringList(estimateSharedKey, []);
      return [];
    }

    List<String> estimateJsonStringList = sharedPreferences.getStringList(estimateSharedKey) ?? [];

    if(estimateJsonStringList.isEmpty) return [];

    List<dynamic> jsonList = estimateJsonStringList.map(
        (jsonString) => jsonDecode(jsonString))
        .toList();


    List<Estimate> estimates = jsonList.map((element) => Estimate.fromMap(element)).toList();

    return estimates;

  } 


  static void saveEstimates(List<Estimate> estimates) async {

    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    List<String> jsonStringList = estimates.map((estimate) => jsonEncode(estimate.toMap())).toList();
    sharedPreferences.setStringList(estimateSharedKey, jsonStringList);

  }

  static Future<FirmDetail> getFirmDetail() async {

    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();

    FirmDetail detail;
    
    if(!sharedPreferences.containsKey(firmDetailSharedKey)){
      detail = placeholderFirmDetail;
      saveFirmDetail(detail);
      return detail;
    }

    String? jsonString = sharedPreferences.getString(firmDetailSharedKey);
    dynamic jsonMap = jsonDecode(jsonString!);

    detail = FirmDetail.fromMap(jsonMap);

    return detail;
  }


  static void saveFirmDetail(FirmDetail firmDetail) async {

    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    
    String jsonString = jsonEncode(firmDetail.toMap());
    
    sharedPreferences.setString(firmDetailSharedKey, jsonString);

  }


  static clearAllEstimates()async{

    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();

    if(!sharedPreferences.containsKey(estimateSharedKey)) return;

    sharedPreferences.remove(estimateSharedKey);
  }


  static Future<int> getFontSizeIncrementFactor() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();

    if(!sharedPreferences.containsKey(fontIncrementFactorSharedKey)){
      saveFontSizeIncrementFactor(0);
      return 0;
    }


    return sharedPreferences.getInt(fontIncrementFactorSharedKey)!;
  }

  static void saveFontSizeIncrementFactor(int fontSizeIncrementFactor) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    sharedPreferences.setInt(fontIncrementFactorSharedKey, fontSizeIncrementFactor);
  }

  static Future<bool> getOpenPdfOnSave() async {

    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();

    if(!sharedPreferences.containsKey(openPdfSharedKey)){
      saveOpenPdf(false);
      return false;
    }

    return sharedPreferences.getBool(openPdfSharedKey)!;

  }

  static void saveOpenPdf(bool flag) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    sharedPreferences.setBool(openPdfSharedKey, flag);
  }
  
  
  static Future<String> loadTheme() async {
    
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    
    if(!sharedPreferences.containsKey(themeSharedKey)){
      saveTheme('light');
      return 'light';
    }
    
    return sharedPreferences.getString(themeSharedKey)!;
  }
  
  static void saveTheme(String theme) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    sharedPreferences.setString(themeSharedKey, theme);
  }
 
}