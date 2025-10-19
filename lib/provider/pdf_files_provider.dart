
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';


class PdfFilesProvider with ChangeNotifier{

  List<File> pdfFiles = [];

  void loadFiles() async {

    Directory docDir = await getApplicationDocumentsDirectory();

    String docDirPath = docDir.path;
    String appDirName = 'vestimate pdfs';
    String appDocDirPath = '$docDirPath/$appDirName';

    Directory appDir = Directory(appDocDirPath);

    if(!await appDir.exists()){
      await appDir.create(recursive: false);
      debugPrint('Creating new directory');
      return;
    }

    Stream<FileSystemEntity> entities = appDir.list(recursive: false);

    pdfFiles = await entities.map((fileEntity) => File(fileEntity.path)).toList();

    notifyListeners();
  }


  void addPdfFile(File pdfFile){
    pdfFiles.add(pdfFile);
    notifyListeners();
  }


  void deleteFiles(Set<int> selectedFileIndices) async {

    for(int fileIndex in selectedFileIndices){

      File pdfFile = pdfFiles[fileIndex];

      pdfFiles.remove(pdfFile);
      await pdfFile.delete();

    }

    notifyListeners();
  }

}
