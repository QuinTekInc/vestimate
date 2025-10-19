// ignore_for_file: sort_child_properties_last

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pdf;
import 'package:provider/provider.dart';
import 'package:vestimate/components/alert_dialog.dart';
import 'package:vestimate/components/button.dart';
import 'package:vestimate/components/pdf_util.dart';
import 'package:vestimate/components/text.dart';
import 'package:vestimate/provider/theme_provider.dart';
import 'package:vestimate/model/models.dart';
import 'package:vestimate/provider/estimates_provider.dart';
import 'package:vestimate/provider/pdf_files_provider.dart';

class EditEstimateItemsPage extends StatefulWidget {

  const EditEstimateItemsPage({super.key});

  @override
  State<EditEstimateItemsPage> createState() => _EditEstimateItemsPageState();

}

class _EditEstimateItemsPageState extends State<EditEstimateItemsPage> {


  bool inSelectionMode = false;
  Set<int> selectedItemIndices = <int>{};

  double widthEightyPercent = 0;

  bool inSupplyMode = false;
  bool savePdfInCheckMode = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }


  void toggleSelected({required int itemIndex, selected = true}){

    if(selected){
      selectedItemIndices.add(itemIndex);
      return;
    }

    selectedItemIndices.remove(itemIndex);

    if(selectedItemIndices.isEmpty) inSelectionMode = false;
  }



  @override
  Widget build(BuildContext context) {

    widthEightyPercent = MediaQuery.of(context).size.width;

    return Scaffold(

      resizeToAvoidBottomInset: true,
      backgroundColor: getThemeProvider(context).themeMap['scaffoldBackgroundColor'],

      appBar: AppBar(
        backgroundColor: inSupplyMode ? Colors.deepPurple : getThemeProvider(context).themeMap['appBarColor'],
        iconTheme: IconThemeData(
          color: !inSupplyMode ? getThemeProvider(context).themeMap['primaryTextColor'] : Colors.white
        ),
        title: HeaderText(
            'Est - ${Provider.of<EstimatesProvider>(context).currentEstimate.name}', fontSize: 16,
            textColor: inSupplyMode ? Colors.white : getThemeProvider(context).themeMap['primaryTextColor']
        ),

        actions: [
          inSelectionMode? buildDeleteButton(): buildPopupMenuButton()
        ],
      ),

      floatingActionButton: inSupplyMode ? null : FloatingActionButton(
        child: const Icon(Icons.edit, color: Colors.white70),
        backgroundColor: Colors.deepPurple,
        onPressed: handleOpenAddItemSheet
      ),

      body:Column(  
        children: [

          buildTotalAmountCard(),

          Expanded(
            child: Provider.of<EstimatesProvider>(context).currentEstimate.items!.isEmpty ? buildPlaceholderWidget(): buildItemsContentView(),
          )
        ],
      ) 
    );
  }

  Center buildPlaceholderWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          HeaderText('No items yet'),
          const CustomText(
            'Click on the button at the bottom right corner of the screen to start items to the estimate.',
            fontSize: 15,
            textAlignment: TextAlign.center,
          )
        ],
      ),
    );
  }


  Widget buildDeleteButton() => Padding(

    padding: const EdgeInsets.only(right: 8),

    child: IconButton(
      onPressed: handleDeleteSelectedItems, 
      icon: const Icon(Icons.delete, color: Colors.redAccent,)
    )
  );


  PopupMenuButton buildPopupMenuButton() =>  PopupMenuButton<String>(

    color: getThemeProvider(context).themeMap['alertDialogColor'],
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: Colors.deepPurple)
    ),
    itemBuilder: (_)  => <PopupMenuEntry<String>>[

      PopupMenuItem(
        value: 'in_supply_mode',
        child: popupItemChild(
            inSupplyMode ? Icons.switch_left : Icons.switch_right,
            inSupplyMode ? 'Edit Mode' : 'Supply Mode'
        ),
      ),

      PopupMenuItem<String>(
        value: 'rename',
        child: popupItemChild(Icons.edit, 'Rename Estimate'),
      ),

      PopupMenuItem<String>(
        value: 'export',
        child: popupItemChild(Icons.document_scanner ,'Export to pdf'),
      ),

      PopupMenuItem<String>(
        value: 'clear_items',
        child: popupItemChild(Icons.delete, 'Clear Items', Colors.redAccent),
      ),

    ],

    onSelected: (String newValue){

      switch(newValue){
        case 'in_supply_mode':
          setState(() => inSupplyMode = !inSupplyMode);
          return;
        case 'rename':
          handleRenamePopPup();
          return;
        case "export":
          handlePdfConversionDialog();
          return;
        case "clear_items":
          handleClearItemsDialog();
          return;
      }

    },
  
  );


  Widget buildTotalAmountCard() => Card(  
    margin: const EdgeInsets.all(8),
    color: getThemeProvider(context).themeMap['cardColor'],
    elevation: 3,
    child: Padding(  
      padding: const EdgeInsets.all(12),
      child: Row(  
        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [

          const CustomText(
            'Total Amount', 
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),

          CustomText(
            Provider.of<EstimatesProvider>(context).currentEstimate.totalEstimateAmount.toStringAsFixed(2),
            fontSize: 15,
            textColor: Colors.deepPurple.shade400,
            fontWeight: FontWeight.w600,
          )
        ],
      ),
    ),
  );


  Widget buildItemsContentView(){
    return !inSupplyMode ? buildItemsView() : buildItemSupplyModeListView();
  }


  ListView buildItemsView() {

    return ListView.separated(
      itemCount: Provider.of<EstimatesProvider>(context).currentEstimate.items!.length,
      separatorBuilder: (_, context) => const Divider(),
      itemBuilder: (_, index) {
          
        EstimateItem item = Provider.of<EstimatesProvider>(context).currentEstimate.items![index];
          
        String itemName = item.itemName ?? '';
        int quantity = item.quantity ?? 0;
        QuantityType qtype = item.qtype ?? QuantityType.piece;
        double price = item.price ?? 0;
        double amount = item.amount;

        bool selected = selectedItemIndices.contains(index);

        Color itemCheckedColor = (item.checked && !selected) ? Colors.deepPurple.shade400 : getThemeProvider(context).themeMap['primaryTextColor']!;
          
        return ListTile(
          selected: selected,
          tileColor: selected ? Colors.deepPurple.shade500 : Colors.transparent,
          leading: Column( 
            mainAxisAlignment: MainAxisAlignment.center, 
            children: [
              HeaderText(quantity.toString(), fontSize: 16, textColor: itemCheckedColor),
              CustomText(qtype.toString(), fontSize: 13, textColor: itemCheckedColor,)
            ],
          ),

          title: HeaderText(itemName, fontSize: 15),

          subtitle: CustomText('Price: ${price.toStringAsFixed(2)}', fontSize: 15,),

          trailing: selected ? Icon(Icons.check_circle, color: Colors.deepPurple.shade400,) :
                    HeaderText(amount.toStringAsFixed(2), fontSize: 16, textColor: itemCheckedColor),
          
          onLongPress: (){

            if(!inSelectionMode){
              setState((){
                inSelectionMode = true;
                toggleSelected(itemIndex: index);
              });
              return;
            }

            setState(() {
              toggleSelected(itemIndex: index, selected: false);
            });

          },

          onTap: (){

            if(!inSelectionMode){
              handleOpenAddItemSheet(inEditMode: true, itemIndex: index);
              return;
            }

            if(selected){
              setState(() => toggleSelected(itemIndex: index,selected: false));
              return;
            }

            setState(() {
              toggleSelected(itemIndex: index);
            });
           
          },
        );
      },
    );
  }

  //shows up when the toggle mode is selected
  Widget buildItemSupplyModeListView(){
    return ListView.separated(
      itemCount: Provider.of<EstimatesProvider>(context).currentEstimate.items!.length,
      itemBuilder: (_, index) => buildSupplyModeCell(index),
      separatorBuilder: (_, index) => const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Divider(),),
    );
  }


  Widget buildSupplyModeCell(int index){

    EstimateItem item = Provider.of<EstimatesProvider>(context).currentEstimate.items![index];

    int quantity = item.quantity!;
    String itemName = item.itemName!;
    double price = item.price!;
    QuantityType qtype = item.qtype!;
    double amount = item.amount;

    bool selected = item.checked;

    Color? selectedColor = getThemeProvider(context).themeMap['estimateItemChecked'];

    return Container(
      padding: const EdgeInsets.all(5),
      width: double.infinity,
      color: selected ?  selectedColor : Colors.transparent,
      child: Row(
        children: [

          Checkbox(
            value: selected,
            onChanged: (newValue) => Provider.of<EstimatesProvider>(context, listen: false).checkItem(itemIndex: index, checked: newValue!),
          ),

          Expanded(
            child: ListTile(
              leading: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  HeaderText(quantity.toString(), fontSize: 16),
                  CustomText(qtype.toString(), fontSize: 13,)
                ],
              ),

              title: HeaderText(itemName, fontSize: 15),
              subtitle: CustomText('Price: ${price.toStringAsFixed(2)}', fontSize: 15,),
              trailing: HeaderText(amount.toStringAsFixed(2)),

            )

          )
        ],
      ),
    );

  }


  void handleDeleteSelectedItems(){

    for(int itemIndex in selectedItemIndices){
      Provider.of<EstimatesProvider>(context, listen: false).removeAt(itemIndex);
    }

    setState(() {
      selectedItemIndices = <int>{};
      inSelectionMode = false;
    } );
  }


  void handleOpenAddItemSheet({int? itemIndex, inEditMode = false}){

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom), //adjusts for the keyborad.
        child: AddItemFragment(inEditMode: inEditMode, itemIndex: itemIndex),
      )
    );

  }

  //pops up a bottom sheet{with a text field} for the user to enter a new name for current estimate
  void handleRenamePopPup(){
    showModalBottomSheet(
      context: context, 
      isScrollControlled: true, 
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: const RenameEstimateModalSheet(),
      )
    );
    
  }


  //todo: converts the item to pdf.
  void handlePdfConversionDialog()async{

    final receiverEntryController = EstimatePdfEntryController();


    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: EstimatePdfRecipientEntry(controller: receiverEntryController,),
      )
    );


    String recipient = receiverEntryController.recipientDetail;
    bool checkedPdf = receiverEntryController.savePdfInCheckMode;

    if(recipient.isEmpty) return;

    handleConvertToPdf(recipient, checkedPdf);

  }

  //converts the current estimate into a pdf document
  void handleConvertToPdf(String recipient, bool checkedPdf) async {

    //get the current estimate
    EstimatesProvider provider = Provider.of<EstimatesProvider>(context, listen: false);
    Estimate estimate = provider.currentEstimate;
    FirmDetail detail = provider.firmDetail;

    //generate the pdf layout document
    pdf.Document document = await generateEstimateDocument( 
      estimate: estimate,
      firmDetail: detail,
      recipient: recipient,
      checkMode: checkedPdf
    );

    File docFile = await savePDF(document: document, estimateName: estimate.name!);
    //close the previous alert dialog
    if(!await docFile.exists()){
      showSimpleAlert(
        context,
        title: 'Save Error',
        content: 'There was an error while converting the estimate to a pdf file. Please try again.\n'
                  'Contact the developer when the problem persist'
      );

      return;
    }

    await showSimpleAlert(
      context,
      title: 'PDF Saved!',
      content: 'The estimate was successfully converted to pdf.'
              '\nPDF was saved to: ${docFile.path}'
    );


    Provider.of<PdfFilesProvider>(context, listen: false).addPdfFile(docFile);

    if(provider.openPdfOnSave){
      openPdfFile(docFile);
    }

  }


  //todo: delete every estimate item from the list.
  void handleClearItemsDialog() => showTwoDecisionAlert(
    context,
    title: 'Delete All Items?',
    contentText:
      'This action would clear all the items in this estimate.\n'
      'NOTE THAT: This action cannot be reversed!\n'
      'Do you wish to continue?',
    doButtonText: 'Clear Items',
    doOnTap: handleClearItems
  );

  void handleClearItems(){
    //clear all the estimate items from the current estimate.
    Provider.of<EstimatesProvider>(context, listen: false).clearAllItems();
    //close the alert dialog
    Navigator.pop(context); //closes the alert dialog.
  }

}



//handles renaming the current estimate to a different name
class RenameEstimateModalSheet extends StatefulWidget {

  const RenameEstimateModalSheet({super.key});

  @override
  State<RenameEstimateModalSheet> createState() => _RenameEstimateModalSheetState();
}

class _RenameEstimateModalSheetState extends State<RenameEstimateModalSheet> {
  final _nameController = TextEditingController();

  EstimatesProvider? estimatesProvider;
  EstimatesProvider get _estimatesProvider => estimatesProvider!;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    estimatesProvider = Provider.of<EstimatesProvider>(context, listen: false);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _nameController.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Container(

      margin: const EdgeInsets.all(3),
      padding: const EdgeInsets.all(8),

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: getThemeProvider(context).themeMap['modalSheetColor'],
        border: Border.all(color: Colors.deepPurple)
      ),

      child: Column(  
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,

        children: [

          HeaderText('Rename Current Estimate', textColor: Colors.deepPurple.shade300),

          const SizedBox(height: 8,),

          const CustomText(
            'Enter a new name for your the current estimate. Note that the new name should be unique and should not be same as the previous name used for the current estimate', 
            textAlignment: 
            TextAlign.center, 
            fontSize: 13,
          ),

          const SizedBox(height: 5,),

          CustomTextField(
            controller: _nameController,
            hintText: 'New Estimate name',
            leadingIcon: Icons.edit_document,
          ),

          const SizedBox(height: 18,),

          CustomButton.withIcon(
            'Save', 
            onPressed: handleRename, 
            icon: Icons.save,
            width: double.infinity,
          )
        ],
      ),
    );

  }

  void handleRename(){

    String newName = _nameController.text;

    if(newName == _estimatesProvider.currentEstimate.name){
      showSimpleAlert(
        context, 
        title: 'Rename Error',
        content: "The new estimate name must be unique and not the same as the current estimate name. '${_estimatesProvider.currentEstimate.name}'"
      );
      return;
    }

    if(_estimatesProvider.isNameExist(newName)){
      showSimpleAlert(
        context, 
        title: 'Rename Error',
        content: "The estimate name, '$newName' already exist in the database. Use another name"
      );
      return;
    }

    _estimatesProvider.renameCurrentEstimate(newName);
    Navigator.pop(context);
  }
}



//handles adding or updating items to the estimate
class AddItemFragment extends StatefulWidget {

  final int? itemIndex;
  final bool inEditMode;

  const AddItemFragment({super.key, this.itemIndex, this.inEditMode = false});

  @override
  State<AddItemFragment> createState() => _AddItemFragmentState();
}

class _AddItemFragmentState extends State<AddItemFragment> {

  final _itemNameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _amountController = TextEditingController();
  
  QuantityType _qtypeValue = QuantityType.piece;

  bool disableAddButton = true;


  @override
  void initState() {
    // TODO: implement initState
    super.initState();


    if(!widget.inEditMode || widget.itemIndex == null) return;

    EstimateItem? item = Provider.of<EstimatesProvider>(context, listen: false).currentEstimate.items![widget.itemIndex!];

    setState(() {
      _itemNameController.text = item.itemName!;
      _quantityController.text = item.quantity!.toString();
      _qtypeValue = item.qtype!;
      _priceController.text = item.price.toString();
      _amountController.text = item.amount.toString();
    });
  }


  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(

      margin: const EdgeInsets.all(3),
      padding: const EdgeInsets.all(8),

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: getThemeProvider(context).themeMap['modalSheetColor'],
        border: Border.all(color: Colors.deepPurple)
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [

          HeaderText('Add Item'),

          const SizedBox(height: 5,),

          CustomTextField(
            controller: _itemNameController,
            hintText: 'Item Name',
            useLabel: true,
            onChanged: checkFields,
          ),

          const SizedBox(height: 8,),

          Row(
            children: [
              Expanded(
                flex: 1,
                child: CustomTextField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  hintText: 'Quantity',
                  useLabel: true,
                  onChanged: checkFields,
                ),
              ),

              Expanded(
                flex: 2,
                child: buildDropdownButton()
              ),
            ],
          ),

          const SizedBox(height: 8,),

          Row(
            children: [

              Expanded(
                child: CustomTextField(
                  controller: _priceController,
                  hintText: 'Price',
                  keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                  useLabel: true,
                  onChanged: checkFields
                ),
              ),


              Expanded(
                child: CustomTextField(
                  controller: _amountController,
                  hintText: 'Amount',
                  useLabel: true,
                  onChanged: checkFields,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8,),

          CustomButton.withText(
            !widget.inEditMode ? 'Add': 'Update',
            width: double.infinity,
            onPressed: !widget.inEditMode ? handleAddItem : handleUpdateItem,
          )
        ],
      ),
    );
  }


  Widget buildDropdownButton(){
    return  Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: getThemeProvider(context).themeMap['cardColor'],
        border: Border.all(color: Colors.black54)
      ),

      child: DropdownButton<QuantityType>(
      
        value: _qtypeValue,

        underline: const Divider(color: Colors.transparent,),
        dropdownColor: getThemeProvider(context).themeMap['alertDialogColor'],
        hint: const CustomText('Quantity Type', fontSize: 15,),
        borderRadius: BorderRadius.circular(12),
        isExpanded: true,
      
        items: List.generate(
          QuantityType.values.length,
          (index) => DropdownMenuItem(
            child: CustomText(QuantityType.values[index].toString(), fontSize: 14,),
            value: QuantityType.values[index],
          )),
                    
        onChanged: (newQType) {
          setState(() => _qtypeValue = newQType!);
          checkFields(null);
        }
      ),
    );
  }

  void checkFields(dynamic newValue){

    setState(() {

      bool quantityFieldEmpty = _quantityController.text.isEmpty;
      bool priceFieldEmpty = _priceController.text.isEmpty;

      int quantity = quantityFieldEmpty ? 0: int.parse(_quantityController.text);
      double price =  priceFieldEmpty ? 0: double.parse(_priceController.text);
      
      double amount = quantity * price;
      _amountController.text = amount.toString();

      disableAddButton = _itemNameController.text.isEmpty || quantityFieldEmpty || priceFieldEmpty;
      
    });
   
  }

  void handleAddItem(){

    String itemName = _itemNameController.text;
    int quantity = int.parse(_quantityController.text);
    QuantityType qtype = _qtypeValue;
    double price = double.parse(_priceController.text);

    EstimateItem item = EstimateItem(itemName: itemName, quantity: quantity, qtype: qtype, price: price);
    Provider.of<EstimatesProvider>(context, listen: false).addEstimateItem(item); //adds the estimate item to the current estimate item.

    Navigator.pop(context);
  }

  void handleUpdateItem(){

    int itemIndex = widget.itemIndex!;

    String itemName = _itemNameController.text;
    int quantity = int.parse(_quantityController.text);
    QuantityType qtype = _qtypeValue;
    double price = double.parse(_priceController.text);

    EstimateItem item = EstimateItem(itemName: itemName, quantity: quantity, qtype: qtype, price: price);
    Provider.of<EstimatesProvider>(context, listen: false).updateItem(itemIndex, item.toMap()); //update the estimate item to it's corresponding.

    Navigator.pop(context); //remove the modal bottom sheet
  }
}



//handles getting the invoice recipient
class EstimatePdfRecipientEntry extends StatefulWidget {

  final EstimatePdfEntryController controller;

  const EstimatePdfRecipientEntry({
    super.key,
    required this.controller,
  });

  @override
  State<EstimatePdfRecipientEntry> createState() => _EstimatePdfRecipientEntryState();
}

class _EstimatePdfRecipientEntryState extends State<EstimatePdfRecipientEntry> {

  final nameController = TextEditingController();
  bool savePdfInCheckMode = false;

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    nameController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(3),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: getThemeProvider(context).themeMap['modalSheetColor'],
        borderRadius: BorderRadius.circular(12)
      ),

      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [

            HeaderText('Convert Estimate To PDF', textColor: Colors.deepPurple.shade400),

            const SizedBox(height: 8),

            const CustomText('To whom is estimate being given ? Enter a brief detail of the recipient in the box provided below', fontSize: 14,),

            const SizedBox(height: 12),

            CustomTextField(
              controller: nameController,
              hintText: 'Recipient Info',
              useLabel: true,
            ),

            const SizedBox(height: 5,),

            Center(
              child: CustomCheckBox(
                  value: savePdfInCheckMode,
                  text: 'Save Pdf in checked Mode',
                  onChanged: (newValue) => setState(() => savePdfInCheckMode = newValue!)
              ),
            ),

            const SizedBox(height: 8,),

            CustomButton.withText(
              'Convert',
              width: double.infinity,
              onPressed: () => handleConvert(),
            ),

            const SizedBox(height: 5),

            CustomButton.withText(
              'Cancel',
              width: double.infinity,
              onPressed: () => Navigator.pop(context),
            )

          ]
      ),
    );
  }

  void handleConvert(){
    String recipient = nameController.text;

    //pass the data gotten to the controller
    widget.controller.recipientDetail = recipient;
    widget.controller.savePdfInCheckMode = savePdfInCheckMode;

    //close the window
    Navigator.pop(context);
  }
}


//write a simple controller for widget here.
//this controller is a read only controller
class EstimatePdfEntryController{

  String recipientDetail = '';
  bool savePdfInCheckMode = false;

  //empty constructor
  EstimatePdfEntryController();

}
