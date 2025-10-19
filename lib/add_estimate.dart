
// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vestimate/components/alert_dialog.dart';
import 'package:vestimate/components/button.dart';
import 'package:vestimate/components/text.dart';
import 'package:vestimate/provider/theme_provider.dart';
import 'package:vestimate/edit_estimate_items.dart';
import 'package:vestimate/model/models.dart';
import 'package:vestimate/provider/estimates_provider.dart';


class AddEstimatePage extends StatefulWidget {
  const AddEstimatePage({super.key});

  @override
  State<AddEstimatePage> createState() => _AddEstimatePageState();
}

class _AddEstimatePageState extends State<AddEstimatePage> {

  bool disableButton = true;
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
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: getThemeProvider(context).themeMap['scaffoldBackgroundColor'],

      appBar: AppBar(
        backgroundColor: getThemeProvider(context).themeMap['appBarColor'],
        iconTheme: appBarIconThemeData(context),
        title: HeaderText('Add Estimate'),
      ),

      body: Column(
            
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
            
        children: [
            
          Icon(
            Icons.add_box,
            color: Colors.deepPurple,
            size: 80,
          ),
            
          CustomText(
            'Type in a name for your new estimate in the text field below. The name must be unique.',
            textAlignment: TextAlign.center,
            fontSize: 15,
          ),
            
          SizedBox(height: 12,),
      
          CustomTextField(
            controller: _nameController,
            hintText: 'Estimate Name',
            useLabel: true,
            onChanged: (newValue) => setState(() {
              disableButton = newValue.isEmpty;
            })
          ),
            
          SizedBox(height: 10,),
            
          CustomButton.withText(
            disable: disableButton,
            'Create Estimate', 
            onPressed: handleCreateEstimate,
          )
      
        ],
      ),
    );
  }

  void handleCreateEstimate(){

    String estimateName = _nameController.text;

    if(_estimatesProvider.isNameExist(estimateName)){

      //todo: show an alert telling the user to change the name since it already exist
      showSimpleAlert(
        context,
        title: 'Estimate Creation Error',
        content: "The estimate name, '$estimateName' already exist. Please enter a new one."
      );
      return;
    }

    Estimate estimate = Estimate(name: estimateName, dateCreated: DateTime.now(), lastEdited: DateTime.now(), items: []);
    _estimatesProvider.addEstimate(estimate);

    //open the place where she would add the items to the list.
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => EditEstimateItemsPage()
    ));

  }
}