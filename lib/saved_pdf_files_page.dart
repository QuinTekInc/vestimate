
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vestimate/components/alert_dialog.dart';
import 'package:vestimate/components/pdf_util.dart';
import 'package:vestimate/components/text.dart';
import 'package:vestimate/provider/pdf_files_provider.dart';
import 'package:share_plus/share_plus.dart' as share_plus;
import 'package:vestimate/provider/theme_provider.dart';


class SavedPdfFilesPage extends StatefulWidget {
  const SavedPdfFilesPage({super.key});

  @override
  State<SavedPdfFilesPage> createState() => _SavedPdfFilesPageState();
}

class _SavedPdfFilesPageState extends State<SavedPdfFilesPage> {

  PdfFilesProvider? filesProvider;
  PdfFilesProvider get _filesProvider => filesProvider!;

  bool inSelectionMode = false;
  Set<int> selectedFileIndices = <int>{};

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    filesProvider = Provider.of<PdfFilesProvider>(context, listen: false);

  }


  void toggleFileItemSelected({required int fileIndex, bool selected = true}){
    if(selected){
      selectedFileIndices.add(fileIndex);
      return;
    }

    selectedFileIndices.remove(fileIndex);

    if(selectedFileIndices.isEmpty){
      inSelectionMode = false;
    }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: getThemeProvider(context).themeMap['scaffoldBackgroundColor'],

      appBar: AppBar(
        backgroundColor: getThemeProvider(context).themeMap['appBarColor'],
        iconTheme: appBarIconThemeData(context),
        title: HeaderText('Estimate PDFs'),
        actions: [

          if(inSelectionMode) IconButton(
              onPressed: shareSelectedPdfs,
              icon: const Icon(Icons.share, color: Colors.deepPurple,)
          ),

          if(inSelectionMode) IconButton(
              onPressed: showDeleteDialog,
              icon: const Icon(Icons.delete, color: Colors.redAccent,)
          )

        ],
      ),

      body: _filesProvider.pdfFiles.isEmpty ? buildEmptyListPlaceholder() : buildPdfsView()

    );
  }


  Widget buildEmptyListPlaceholder(){
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,

        children: [

          Icon(Icons.file_present, size: 50, color: Colors.deepPurple.shade400,),

          const SizedBox(height: 8,),

          HeaderText('No PDF FILES', textColor: Colors.deepPurple.shade400),

          const SizedBox(height: 8,),

          const CustomText(
              'All estimate PDFs appear here.',
            fontSize: 13,
          )

        ],
      ),
    );
  }

  ListView buildPdfsView(){

    return ListView.separated(
      itemCount: _filesProvider.pdfFiles.length,
      
      separatorBuilder: (_, index) => const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Divider()),

      itemBuilder: (_, index){

        File pdfFile = _filesProvider.pdfFiles[index];

        bool selected = selectedFileIndices.contains(index);

        return ListTile(
          leading: Icon(Icons.document_scanner_rounded, size: 30, color: Colors.deepPurple.shade400,),
          title: CustomText(
            extractFileName(pdfFile.path),
            fontWeight: FontWeight.w600,
            fontSize: 15,
            padding: EdgeInsets.zero,
          ),

          trailing: selected ? const Icon(Icons.check_circle, color: Colors.deepPurple, size: 30,) : null,

          onLongPress: (){
            if(!inSelectionMode){
              setState((){
                inSelectionMode = true;
                toggleFileItemSelected(fileIndex: index);
              });
              return;
            }

            setState(() {
              toggleFileItemSelected(fileIndex: index, selected: false);
            });
          },

          onTap: () {

            if(!inSelectionMode){
              openPdfFile(pdfFile);
              return;
            }

            setState(() {
              toggleFileItemSelected(fileIndex: index, selected: !selected);
            });

          }
          ,
        );
      },
    );
  }



  void showDeleteDialog() => showTwoDecisionAlert(
    context,
    title: 'Delete PDFs?',
    contentText: 'This action would delete the selected estimate PDFs from the file system.\n'
          'NOTE THAT: This action cannot be reversed!\n'
          'Do you wish to continue?',
    doButtonText: 'Delete',
    doOnTap: deleteSelectedPdfs
  );


  //todo: function to share the pdf
  void shareSelectedPdfs() async {

    List<share_plus.XFile> xFiles = [];

    for(int index in selectedFileIndices){
      File pdfFile = _filesProvider.pdfFiles[index];
      share_plus.XFile pdfXFile = share_plus.XFile(pdfFile.path);
      xFiles.add(pdfXFile);
    }

    //pass it share plus to share the image
    await share_plus.Share.shareXFiles(xFiles);

    setState(() {
      inSelectionMode = false;
      selectedFileIndices = <int>{};
    });

  }

  //todo: function delete the pdf
  void deleteSelectedPdfs(){
    _filesProvider.deleteFiles(selectedFileIndices);
    setState(() {
      selectedFileIndices = <int>{};
      inSelectionMode = false;
    });
    Navigator.pop(context); //closes the alert dialog
  }

}


String extractFileName(String filePath){
  int lastIndexOfSlash = filePath.lastIndexOf('/');
  return filePath.substring(lastIndexOfSlash+1);
}

