
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:open_file/open_file.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';
import 'package:vestimate/model/models.dart';
import 'package:path_provider/path_provider.dart';


const String checkMark = '\u2714';

Font? customRegularFont;
Font? customBoldFont;
Font? customItalizedFont;

Future<Font> loadCustomFont(String fontPath)async{
  final fontData = await rootBundle.load(fontPath);
  final font = Font.ttf(fontData);
  return font;
}


Future<Document> generateEstimateDocument({
  required Estimate estimate,
  required FirmDetail firmDetail,
  required String recipient,
  required bool checkMode,
}) async {

  final document = Document();
  customRegularFont = await loadCustomFont('fonts/Poppins-Regular.ttf');
  customBoldFont = await loadCustomFont('fonts/Poppins-Bold.ttf');
  customItalizedFont = await loadCustomFont('fonts/Poppins-Italic.ttf');

  document.addPage(
    MultiPage(
      
      pageFormat: PdfPageFormat.a4,
      
      build: (context) => [

        buildPdfHeader(firmDetail),

        SizedBox(height: 4),

        Divider(),

        //details of the person and some small details of the estimate which includes create date,
        buildDetails(estimate, recipient),

        SizedBox(height: 8),

        //the table view
        pdfText(
          'Items',
          fontWeight: FontWeight.bold,
          fontSize: 17
        ),

        SizedBox(height: 5),

        checkMode ? buildCheckedTableView(estimate.items!) : buildTableView(estimate.items!),

        SizedBox(height: 2),
        //simple row to show the total amount of the estimate
        buildPricingView(estimate.totalEstimateAmount)        

      ],

      footer:  (context) => buildPdfFooter()
     
    )
  );

  return document;

}


//pdf header
Widget buildPdfHeader(FirmDetail firmDetail){
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      //name of the firm
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [

          pdfText(
            firmDetail.firmName!,
            fontSize: 17,
            fontWeight: FontWeight.bold
            
          ),

          if(firmDetail.alias != null || firmDetail.alias!.isNotEmpty) pdfText(
            firmDetail.alias!,
            fontSize: 13,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.bold
          ),

          pdfText(
            'Location: ${firmDetail.address!}',
            fontSize: 14,
            fontStyle: FontStyle.italic,
          ),

          pdfText(
            'Phone: ${firmDetail.phoneNumber}',
            fontSize: 14,
            fontStyle: FontStyle.italic
            
          ),

          if(firmDetail.email != null || firmDetail.email!.isNotEmpty) pdfText(
            'Email/Website: ${firmDetail.email}',
              fontSize: 14,
              fontStyle: FontStyle.italic
          ), 
        ]
      ),

      //date the estimate was printed or converted to a pdf.
      pdfText(
        formatDate(DateTime.now()),
      )
    ]
  );
}


//pdf footer
Widget buildPdfFooter() {
  return Row(
  children: [
  
    Expanded(child: Divider(),),


    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),  
      child: pdfText(
        'We hope to see you soon!. Thanks for doing business with us :-)', 
        fontStyle: FontStyle.italic,
        fontSize: 13
      ),
    ),
    
    Expanded(child: Divider(),),
  ]
);
}


//recipient details
Widget buildDetails(Estimate estimate, String recipient){
  return Column(
    mainAxisAlignment: MainAxisAlignment.start, 
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.max, 
    children: [


      pdfText('Estimate Info', fontWeight: FontWeight.bold, fontSize: 16),
      SizedBox(height: 5),

      buildDetailFieldRow(field: 'Receiver: ', value: recipient),
      SizedBox(height: 3),

      buildDetailFieldRow(field: 'Date Created: ', value: formatDate(estimate.dateCreated!)),
      SizedBox(height: 3),

      buildDetailFieldRow(field: 'Last Edited: ', value: formatDate(estimate.lastEdited!))
    
      
      
    ]
  );
}


Widget buildDetailFieldRow({required String field, required String value}){
  return Row(  
    mainAxisAlignment: MainAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      pdfText(field, fontSize: 15, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic),
      SizedBox(width: 3),
      pdfText(value, fontSize: 15)
    ]
  );
}



Widget buildTableView(List<EstimateItem> estimateItems){

  List<String> headers = ["Qty", "Item", "Unit Price", "Amount"];

  List<List<String?>> itemData = estimateItems.map((item){
    return [
      '${item.quantity} ${item.qtype.toString()}', 
      item.itemName, item.price!.toStringAsFixed(2), 
      item.amount.toStringAsFixed(2)
    ];
  }).toList();


  final headerAndCellAlignments = {
    0: Alignment.centerRight,
    1: Alignment.centerLeft,
    2: Alignment.centerRight,
    3: Alignment.centerRight
  };

  return Table.fromTextArray(
    headers: headers,
    headerDecoration: BoxDecoration(
      color: PdfColors.grey.shade(0.4),
      border: Border.all(width: 1.5)
    ),
    headerStyle: TextStyle(
      font: customRegularFont!,
      fontBold: customBoldFont,
      fontWeight: FontWeight.bold,
      fontSize: 15
    ),
    headerAlignments: headerAndCellAlignments,
    data: itemData,
    cellAlignments: headerAndCellAlignments,
    cellStyle: TextStyle(
      font: customRegularFont,
      fontSize: 14
    )
  );
}


//table view with a column for checkboxes
Widget buildCheckedTableView(List<EstimateItem> estimateItems){

  List<String> headers = ["Stat", "Qty", "Item", "Unit Price", "Amount"];

  List<List<String?>> itemData = estimateItems.map((item){
    final String checkedString = item.checked ? checkMark : '';
    return [
      checkedString,
      '${item.quantity} ${item.qtype.toString()}',
      item.itemName, item.price!.toStringAsFixed(2),
      item.amount.toStringAsFixed(2)
    ];
  }).toList();


  final headerAndCellAlignments = {
    0: Alignment.center,
    1: Alignment.centerRight,
    2: Alignment.centerLeft,
    3: Alignment.centerRight,
    4: Alignment.centerRight
  };

  return Table.fromTextArray(
      headers: headers,
      headerDecoration: BoxDecoration(
        color: PdfColors.grey.shade(0.4),
        border: Border.all(width: 1.5)
      ),
      headerStyle: TextStyle(
        font: customRegularFont!,
        fontBold: customBoldFont,
        fontWeight: FontWeight.bold,
        fontSize: 15
      ),
      headerAlignments: headerAndCellAlignments,
      data: itemData,
      cellAlignments: headerAndCellAlignments,
      cellStyle: TextStyle(
          font: customRegularFont,
          fontSize: 14
      ),
  );

}

//the total amount of the estimate
Widget buildPricingView(double totalAmount){
  return Row(  
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Container(
        padding: const EdgeInsets.all(8),  
        decoration: BoxDecoration(
          border: Border.all(width: 1, color: PdfColors.black),
          color: PdfColors.grey.shade(0.4)
        ),

        child: pdfText(
          'Total Amount',
          fontSize: 15,
          fontWeight: FontWeight.bold  
        )

      ),

      Container(

        padding: const EdgeInsets.all(8),  
        decoration: BoxDecoration(
          border: Border.all(width: 1, color: PdfColors.black),
        ),

        child: pdfText(
          totalAmount.toStringAsFixed(2),
          fontSize: 15,
          fontWeight: FontWeight.bold
        )
      )
    ]
  );
}

//
Text pdfText(String text, {double fontSize = 13, FontWeight fontWeight = FontWeight.normal, FontStyle fontStyle = FontStyle.normal}){

  return Text(  
    text,
    style: TextStyle(  
      font: customRegularFont!,
      fontBold: customBoldFont,
      fontItalic: customItalizedFont,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle
    )
  );
}



Future<File> savePDF({required Document document, required String estimateName}) async {

  //get the byte array for the document
  final docBytes = await document.save();

  //get the temporary directory
  final documentsDirectory = await getApplicationDocumentsDirectory();

  String docDirPath = documentsDirectory.path;
  String appDocDirName = 'vestimate pdfs';
  String appDocDirPath = '$docDirPath/$appDocDirName';

  Directory dir = Directory(appDocDirPath);

  if(!await dir.exists()){
    await dir.create(recursive: false);
  }

  String fileName = 'est_$estimateName.pdf';
  String filePath = '$appDocDirPath/$fileName';

  //create the file with the information above
  File docFile = File(filePath);

  //write the document bytes to the created file
  await docFile.writeAsBytes(docBytes);

  return docFile;
}


String formatDate(DateTime dt){

  //date(day month,year), time(hh:mm meridian)

  final monthNames=['Jan', 'Feb', 'Mar', 'April', 'May', 'June',
                'July', 'Aug', 'Sept', 'Nov', 'Dec'];
  
  int day = dt.day;
  int month = dt.month;
  int year = dt.year;

  String dateStr = '${monthNames[month-1]} $day, $year';

  int hour = dt.hour;
  int minute = dt.minute;

  String meridian = 'am';

  if(hour >= 12) meridian = 'pm';

  hour = hour % 12;
  String timeStr = '$hour:$minute $meridian';

  return '$dateStr, $timeStr';
  
}


void openPdfFile(File pdfFile) async => await OpenFile.open(pdfFile.path);