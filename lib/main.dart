
// ignore_for_file: prefer_const_constructors, sort_child_properties_last, prefer_const_literals_to_create_immutables


import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vestimate/add_estimate.dart';
import 'package:vestimate/components/alert_dialog.dart';
import 'package:vestimate/components/pdf_util.dart';
import 'package:vestimate/components/text.dart';
import 'package:vestimate/provider/theme_provider.dart';
import 'package:vestimate/edit_estimate_items.dart';
import 'package:vestimate/model/models.dart';
import 'package:vestimate/provider/estimates_provider.dart';
import 'package:vestimate/provider/pdf_files_provider.dart';
import 'package:vestimate/saved_pdf_files_page.dart';
import 'package:vestimate/settings.dart';

void main(){

  runApp(
    MultiProvider(
      providers: [
        
        ChangeNotifierProvider(
            create: (context) => ThemeProvider()
        ),

        ChangeNotifierProvider(
          create: (context) => EstimatesProvider(),
        ),

        ChangeNotifierProvider(
          create: (context) => PdfFilesProvider(),
        ),
      ],

      child: VestimateApp(),
    )
  );
}




class VestimateApp extends StatelessWidget {

  const VestimateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: getThemeProvider(context).inDarkMode ? Brightness.dark : Brightness.light
      ),
      home:  Homepage()
    );
  }

}


class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {

  //estimates provider
  EstimatesProvider? estimatesProvider; //the will only be used for method calls.
  EstimatesProvider get _estimatesProvider => estimatesProvider!;

  //pdf files provider
  PdfFilesProvider? filesProvider;
  PdfFilesProvider get _filesProvider => filesProvider!;

  bool isLoading = true;

  bool inSelectionMode = false;
  Set<int> selectedEstimateIndices = <int>{};

  @override
  void initState() {
    super.initState();

    estimatesProvider = Provider.of<EstimatesProvider>(context, listen: false);
    filesProvider = Provider.of<PdfFilesProvider>(context, listen: false);

    estimatesProvider!.init();//loads the estimates, firm details, font-size.;
    filesProvider!.loadFiles(); //loads the estimate pdf from the file system

    setState(() => isLoading = false);
  
  }


  void toggleSelected({required estimateIndex, bool selected = true}){

    if(selected){
      selectedEstimateIndices.add(estimateIndex);
      return;
    }

    selectedEstimateIndices.remove(estimateIndex);

    if(selectedEstimateIndices.isEmpty){
      inSelectionMode = false;
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
    
      backgroundColor: getThemeProvider(context).themeMap['scaffoldBackgroundColor'],

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            //title of the application
            buildHeaderSection(),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    //row to show the number of estimates created.
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: buildInfoCard(
                          title: 'Items Count',
                          itemsLength: Provider.of<EstimatesProvider>(context).estimates.length,
                          subDetail: 'Estimates made so far'
                      ),
                    ),


                    //todo: show the first five recently saved estimate pdf in a horizontal row.
                    if(Provider.of<PdfFilesProvider>(context).pdfFiles.isNotEmpty) buildSamplePdfFiles(),

                    if(Provider.of<PdfFilesProvider>(context).pdfFiles.isNotEmpty) SizedBox(height: 8),

                    Row(
                      children: [
                        SizedBox(width: 10,),

                        Icon(Icons.list, size: 30, color: Colors.deepPurple,),
                        HeaderText('Items', textColor: Colors.deepPurple.shade400)
                      ],
                    ),


                    //shows the items in the list view.
                    Container(
                      padding: EdgeInsets.all(5),
                      margin: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: getThemeProvider(context).themeMap['cardColor'],
                          borderRadius: BorderRadius.circular(12)
                      ),

                      child: buildContentSection(),
                    )

                  ],
                ),
              ),
            )
                
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        child:  Icon(Icons.add, size: 30, color: Colors.white,),
        backgroundColor: Colors.deepPurple.shade400,
        onPressed: handleHandleAddEstimate,
      ),
    );
  }

  Widget buildHeaderSection(){
    return Padding(
      padding: EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

          //the application's title or app's name
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [

              Image.asset(
                'lib/assets/estimate.png',
                height: 40,
                width: 40,
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  HeaderText('Vestimate', fontSize: 18, textColor: Colors.deepPurple),
                  CustomText("Make estimates on the go!", fontSize: 13,)
                ],
              ),
            ],
          ),

          inSelectionMode? buildDeleteButton() : buildSettingsButton()
        ],
      ),
    );
  }


  IconButton buildDeleteButton() => IconButton(
    onPressed: handleDeleteEstimatesDialog, 
    icon: Icon(Icons.delete, color: Colors.redAccent,)
  );


  IconButton buildSettingsButton() => IconButton(  
    onPressed: handleOpenSettings,
    icon: Container(
      padding: EdgeInsets.all(5),
      decoration: BoxDecoration( 
        borderRadius: BorderRadius.circular(12),
        color: getThemeProvider(context).themeMap['cardColor']
      ),
      child: Icon(Icons.settings, size: 30, color: Colors.deepPurple.shade400)
    ),
  );



  Widget buildInfoCard({required String title, required int itemsLength, required String subDetail}){
    return Card(
      color: getThemeProvider(context).themeMap['cardColor'],
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,

          children: [

            Row(
              children: [
                Icon(Icons.book, color: Colors.deepPurple,),
                HeaderText(title, fontSize: 14, textColor: Colors.deepPurple),
              ],
            ),
            
            
            CustomText(
              itemsLength.toString(),
              fontSize: 30,
            ),
            
            CustomText(
              subDetail,
              fontSize: 14,
            ),
          ],
        ),
      )
    );
  }


  Widget buildSamplePdfFiles(){

    List<File> fileSamples = [];

    for(File pdfFile in Provider.of<PdfFilesProvider>(context).pdfFiles){
      fileSamples.add(pdfFile);
      if(fileSamples.length == 5 || _filesProvider.pdfFiles.indexOf(pdfFile) == _filesProvider.pdfFiles.length - 1){
        break;
      }
    }

    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.all(8),
      width: double.infinity,
      decoration: BoxDecoration(
        color: getThemeProvider(context).themeMap['cardColor'],
        borderRadius: BorderRadius.circular(12)
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
      
        children: [
      
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              HeaderText('Saved PDFs', fontSize: 18, textColor: Colors.deepPurple.shade400),
              TextButton.icon(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const SavedPdfFilesPage()
                    )
                ),
                label: CustomText('Show All', fontSize: 14, textColor: Colors.deepPurple, padding: EdgeInsets.zero,),
                icon: Icon(Icons.arrow_forward_ios, size: 18,),
                iconAlignment: IconAlignment.end,
              )
            ],
          ),

          SizedBox(height: 8,),
      
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
      
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for(File file in fileSamples) buildSamplePdfCell(file),
              ],
            ),
          ),
        ],
      ),
    );

  }


  Widget buildSamplePdfCell(File pdfFile){
    return GestureDetector(
      onTap: () => openPdfFile(pdfFile),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Card(
            color: getThemeProvider(context).themeMap['cardColor'],
            child: Container(
              padding: const EdgeInsets.all(8.0),
              width: 50,
              height: 50,
              child: Icon(CupertinoIcons.book, size: 30, color: Colors.deepPurple.shade300,),
            ),
          ),

          const SizedBox(height: 5),

          SizedBox(
            width: 150,
            child: CustomText(
              extractFileName(pdfFile.path),
              textAlignment: TextAlign.center,
              maxLines: 2,
            )
          )
        ],
      ),
    );
  }


  Widget buildContentSection(){

    Widget currentWidget = buildLoadingPlaceholder();

    if(!isLoading){

      if(_estimatesProvider.estimates.isEmpty){
        currentWidget = buildEmptyPlaceholder();
      }else{
        currentWidget = buildEstimatesListView();
      }
    }

    return currentWidget;
  }

  //shown when getting the estimates from the life
  Widget buildLoadingPlaceholder() => Center(
    child: Column(  
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularProgressIndicator(color: Colors.deepPurple,),
        SizedBox(height: 10,),
        CustomText('Loading estimates. Please wait', textAlignment: TextAlign.center, fontSize: 15,)
      ],
    ),
  );


  //shown when there's no estimtes stored in the database
  Widget buildEmptyPlaceholder(){
    return Center(  
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          Icon(Icons.list_alt, size: 60, color: Colors.deepPurple.shade400,),
          SizedBox(height: 8,),

          HeaderText('No estimates Yet!', textColor: Colors.deepPurple.shade300),
          SizedBox(height: 5,),

          CustomText("Press the '+' button to add estimate to the list.", fontSize: 14, textAlignment: TextAlign.center,)
        ],
      ),
    );
  }


  //where the estimates data is populated.
  ListView buildEstimatesListView() {

    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: Provider.of<EstimatesProvider>(context).estimates.length,
      itemBuilder: (_, index) {

        Estimate estimate = _estimatesProvider.estimates[index];

        bool selected = inSelectionMode && selectedEstimateIndices.contains(index);
        
        return ListTile(

          selected: selected,

          leading: selected ? Icon(Icons.check_circle, color: Colors.deepPurple.shade400,) : CircleAvatar(
            backgroundColor: Colors.purple.shade100,
            child: HeaderText((index+1).toString(), textColor: Colors.deepPurple)
          ),
        
          title: HeaderText(estimate.name!, fontSize: 15),
          subtitle: CustomText(
            formatDate(estimate.dateCreated!),
            fontSize: 13,
          ),

          trailing: HeaderText(
            estimate.totalEstimateAmount.toStringAsFixed(2),
            fontSize: 17,
            textColor: Colors.deepPurple.shade400
          ),

          onLongPress: (){

            if(!inSelectionMode){
              setState((){
                inSelectionMode = true;
                toggleSelected(estimateIndex: index);
              });
              return;
            }

            setState(() {
              toggleSelected(estimateIndex: index, selected: false);
            });

          },

          onTap: () {

            if(!inSelectionMode){
              handleEstimateListTilePressed(estimate);
              return;
            }

            setState(() {
              toggleSelected(estimateIndex: index, selected: !selected);
            });
            
          },
        );
      },
      separatorBuilder: (context, index) => Divider(),
    );
  }


  //function that runs when the user clicks on a estimate
  void handleEstimateListTilePressed(Estimate estimate){
    _estimatesProvider.setCurrentEstimate(estimate);
    Navigator.push(
      context, 
      MaterialPageRoute(builder: (_) => EditEstimateItemsPage())
    );
  }


  //moves the user the add estimate
  void handleHandleAddEstimate() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => AddEstimatePage()
    )
  );

  void handleDeleteEstimatesDialog() => showTwoDecisionAlert(
    context,
    title: 'Delete Estimates?',
    contentText: 'Selected estimates will be deleted from the database.'
      'NOTE THAT: This action cannot be reversed!\n'
      'Do you wish to continue?',
    doButtonText: 'Delete',
    doOnTap: handleDeleteSelectedEstimates
  );


  void handleDeleteSelectedEstimates(){

    for(int estimateIndex in selectedEstimateIndices){
      _estimatesProvider.removeEstimateAt(estimateIndex);
    }

    Navigator.pop(context); //closes the alert dialog

    setState((){
      selectedEstimateIndices = <int>{}; //clears the selected estimate indexes list
      inSelectionMode = false;
    });

  }


  //moves to the settings page.
  void handleOpenSettings() => Navigator.push(
    context,
    MaterialPageRoute(  
      builder: (_) => const SettingsPage()
    )
  );

}