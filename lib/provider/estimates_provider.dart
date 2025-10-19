

import 'package:flutter/material.dart';
import 'package:vestimate/model/model_util.dart';
import 'package:vestimate/model/models.dart';


class EstimatesProvider with ChangeNotifier{

  //the font increment factor
  int fontSizeIncrementFactor = 0;

  void getFontSizeIncrementFactor() async{
    fontSizeIncrementFactor = await ModelUtil.getFontSizeIncrementFactor();
    notifyListeners();
  }

  void increaseFontBy(int newFontSizeIncrement){
    fontSizeIncrementFactor = newFontSizeIncrement;
    saveNewFontSize();
    notifyListeners();
  }


  void saveNewFontSize(){
    ModelUtil.saveFontSizeIncrementFactor(fontSizeIncrementFactor);
  }


  bool openPdfOnSave = false;

  void loadOpenPdfOnSave()async{
    openPdfOnSave = await ModelUtil.getOpenPdfOnSave();
    notifyListeners();
  }

  void saveNewOpenPdfOnSave(bool newValue){
    openPdfOnSave = newValue;
    ModelUtil.saveOpenPdf(newValue);
  }

  //the firm details
  FirmDetail? _firmDetail;
  FirmDetail get firmDetail => _firmDetail!;


  List<Estimate> estimates = [];

  Estimate? _currentEstimate;
  Estimate get currentEstimate => _currentEstimate!;



  void init(){
    getFontSizeIncrementFactor();
    loadFirmDetail();
    loadEstimates();
    loadOpenPdfOnSave();
  }


  void loadFirmDetail() async{
    _firmDetail = await ModelUtil.getFirmDetail();
    notifyListeners();
  }

  void updateFirmDetail({required String firmName, String alias = '', required String address, required String phoneNumber, String email = ''}) async{
    _firmDetail!.firmName = firmName;
    _firmDetail!.alias = alias;
    _firmDetail!.address = address;
    _firmDetail!.phoneNumber = phoneNumber;
    _firmDetail!.email = email;
    ModelUtil.saveFirmDetail(_firmDetail!);
    notifyListeners();
  }

  void loadEstimates() async {
    estimates = await ModelUtil.getEstimates();
    notifyListeners();
  }

  void removeEstimateAt(int estimateIndex){
    estimates.removeAt(estimateIndex);
    saveEstimates();
    notifyListeners();
  }

  void setCurrentEstimate(Estimate estimate){
    _currentEstimate = estimate;
    notifyListeners();
  }

  void renameCurrentEstimate(String newName){
    _currentEstimate!.name = newName;
    updateLastEdited();
    saveEstimates();
    notifyListeners();
  }


  bool isNameExist(String estimateName){
    return estimates.where((estimate) => estimate.name == estimateName).toList().isNotEmpty;
  }

  void addEstimate(Estimate estimate){
    estimates.add(estimate);
    setCurrentEstimate(estimate);
    saveEstimates();
    notifyListeners();
  }

  void removeEstimate(index){
    estimates.remove(index);
    saveEstimates();
    notifyListeners();
  }


  void addEstimateItem(EstimateItem item){
    _currentEstimate!.items!.add(item);
    updateLastEdited();
    calculateTotalAmount();
    saveEstimates();
    notifyListeners();
  }

  void removeAt(int itemIndex){
    _currentEstimate!.items!.removeAt(itemIndex);
    calculateTotalAmount();
    updateLastEdited();
    saveEstimates();
    notifyListeners();
  }


  void updateItem(int itemIndex, Map<String, dynamic> itemMap){
    _currentEstimate!.items![itemIndex] = EstimateItem.fromMap(itemMap);
    calculateTotalAmount();
    updateLastEdited();
    saveEstimates();
    notifyListeners();
  }
  
  void checkItem({required int itemIndex, bool checked = false}){
    _currentEstimate!.items![itemIndex].checked = checked;
    saveEstimates();
    notifyListeners();
  }

  void clearAllItems(){
    _currentEstimate!.items!.clear();
    calculateTotalAmount();
    updateLastEdited();
    saveEstimates();
    notifyListeners();
  }

  void calculateTotalAmount(){
    double sum = 0;

    for(EstimateItem item in _currentEstimate!.items!){
      sum += item.amount;
    }

    _currentEstimate!.totalEstimateAmount = sum;
    notifyListeners();
  }

  void updateLastEdited(){
    _currentEstimate!.lastEdited = DateTime.now();
    notifyListeners();
  }

  void saveEstimates(){
    ModelUtil.saveEstimates(estimates);
    notifyListeners();
  }

}