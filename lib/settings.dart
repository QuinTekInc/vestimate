
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vestimate/components/alert_dialog.dart';
import 'package:vestimate/components/button.dart';
import 'package:vestimate/components/text.dart';
import 'package:vestimate/provider/theme_provider.dart';
import 'package:vestimate/model/models.dart';
import 'package:vestimate/provider/estimates_provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

  int fontSizeIncrementFactor = 0;
  Map<int, String> fontSizeStringMap = {-1:'Small', 0: 'Normal', 1: 'Large', 2: 'Larger', 3: 'Largest', 4: 'Largest',};
  bool openPdfOnSave = false;

  EstimatesProvider? estimatesProvider;
  EstimatesProvider get _estimatesProvider => estimatesProvider!;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    estimatesProvider = Provider.of<EstimatesProvider>(context, listen: false);

    fontSizeIncrementFactor = estimatesProvider!.fontSizeIncrementFactor;
    openPdfOnSave = estimatesProvider!.openPdfOnSave;
  }
  
  @override
  Widget build(BuildContext context) {

    EstimatesProvider estimatesProvider = Provider.of<EstimatesProvider>(context);
    FirmDetail? detail = estimatesProvider.firmDetail;

    return Scaffold(  
      backgroundColor: getThemeProvider(context).themeMap['scaffoldBackgroundColor'],
      appBar: AppBar(
        backgroundColor: getThemeProvider(context).themeMap['appBarColor'],
        iconTheme: appBarIconThemeData(context),
        title: HeaderText('Settings', fontSize: 17),
      ),

      body: SingleChildScrollView(

        child: Column(  
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            //firm detail
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(8),
        
              decoration: BoxDecoration( 
                borderRadius: BorderRadius.circular(12),
                color: getThemeProvider(context).themeMap['cardColor']
              ),
              
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
        
                  HeaderText('Firm Detail', textColor: Colors.deepPurple),
        
                  const CustomText(
                    'This detail appear on the pdf document of an estimate.', 
                    fontSize: 13,
                  ),
        
                  const SizedBox(height: 8,),
        
                  detailText(field: 'Name:', value: detail.firmName!),
                  buildDivider(),

                  detailText(field: 'Alias:', value: detail.alias!),
                  buildDivider(),

                  detailText(field: 'Address:', value: detail.address!),
                  buildDivider(),

                  detailText(field: 'Phone:', value: detail.phoneNumber!),
                  buildDivider(),

                  detailText(field: 'Email:', value: detail.email!),
                  buildDivider(),
        
                  //edit button.
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      label: const CustomText('Edit Info', textColor: Colors.deepPurple, fontSize: 14, fontWeight: FontWeight.w600,),
                      icon: const Icon(Icons.edit, color: Colors.deepPurple, size: 16,),
                      iconAlignment: IconAlignment.end,
                      onPressed: handleOpenEditInfo,
                    ),
                  )
                ],
              ),
            ),


            //option to open pdf on save
            Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(8),
              width: double.infinity,
              decoration: BoxDecoration(
                color:getThemeProvider(context).themeMap['cardColor'],
                borderRadius: BorderRadius.circular(12)
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [

                  Icon(Icons.edit_document, size: 30, color: Colors.deepPurple.shade400,),

                  const SizedBox(width: 8,),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomText(
                          'Open PDF on save',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          textColor: Colors.deepPurple.shade400,
                        ),
                    
                        const SizedBox(height: 3,),
                    
                        const CustomText(
                          'Open the pdf document when an estimate is converted to pdf',
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                        )
                      ],
                    ),
                  ),

                  Switch(
                    value: openPdfOnSave,
                    onChanged: (newValue) => setState((){
                      openPdfOnSave = newValue;
                      _estimatesProvider.saveNewOpenPdfOnSave(newValue);
                    }),
                  )
                ],
              ),
            ),
        

            //edit the application's user interface
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(8),
        
              decoration: BoxDecoration( 
                borderRadius: BorderRadius.circular(12),
                color: getThemeProvider(context).themeMap['cardColor']
              ),
              
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
        
                children: [
        
                  HeaderText('User Interface', textColor: Colors.deepPurple),
        
                  const CustomText(
                    'Adjust the how the application looks.', 
                    fontSize: 13,
                  ),
        
                  const SizedBox(height: 8,),

                  //toggle on and off dark mode
                  buildThemeChangeWidget(),

                  const SizedBox(height: 8,),

                  buildDivider(),

                  const SizedBox(height: 8,),

                  buildFontChangeWidget()
        
                ],
              ),
            ),

            //about the application
            Card(
              elevation: 2,
              margin: const EdgeInsets.all(8),
              color: getThemeProvider(context).themeMap['cardColor'],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),

              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),

                leading: Icon(Icons.info, size: 35, color: Colors.deepPurple.shade400,),
                title: HeaderText('About Vestimate', fontSize: 14, textColor: Colors.deepPurple.shade400),
                subtitle: const CustomText('See some details about this application', fontSize: 13,),

                onTap: handleOpenAbout,
              ),
            )
        
          ],
        ),
      ),
    );
  }

  Widget buildDivider(){
    return const Padding(  
      padding: EdgeInsets.symmetric(horizontal: 18),
      child: Divider(),
    );
  }

  Widget detailText({required String field, required String value}){
    return Row(

      children: [

        CustomText(
          field,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          textColor: Colors.deepPurple.shade300,
        ),

        Expanded(
          child: CustomText(
            value,
            fontSize: 15,
          ),
        )
      ],
    );
  }


  Widget buildThemeChangeWidget(){
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [

        Icon(Icons.dark_mode, color: Colors.deepPurple.shade300,),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeaderText(
                  'Dark Theme',
                  fontSize: 14,
                  textColor: Colors.deepPurple.shade300
              ),

              const CustomText(
                'Change from light theme to dark theme. Dark theme helps reduce power consumption',
                fontSize: 13,
              )
            ],
          ),
        ),

        Switch(
            value: Provider.of<ThemeProvider>(context).inDarkMode,
            onChanged: (bool newValue) => Provider.of<ThemeProvider>(context, listen: false).changeTheme(newValue)
        )

      ],
    );
  }


  Widget buildFontChangeWidget(){
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,

      children: [

        HeaderText('Adjust Font Size', fontSize: 14, textColor: Colors.deepPurple.shade300),

        Center(
          child: Slider(
            value: fontSizeIncrementFactor.toDouble(),
            min: -1,
            max: 4,
            divisions: 4,
            label: fontSizeIncrementFactor.toString(),
            onChanged: (double newValue){
              fontSizeIncrementFactor = newValue.toInt();
              Provider.of<EstimatesProvider>(context, listen: false).increaseFontBy(fontSizeIncrementFactor);
              setState(() {});
            },
          ),
        ),

        Center(
          child: CustomText(fontSizeStringMap[fontSizeIncrementFactor]!, fontSize: 13, fontWeight: FontWeight.w600,),
        )

      ],
    );
  }


  void handleOpenEditInfo(){
    showModalBottomSheet(
      context: context, 
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: const EditFirmDetailPage(),
      )
    );
  }

   //todo: will implement a page to show some information about the application
  void handleOpenAbout(){
    showSimpleAlert(
      context,
      icon: Image.asset('lib/assets/estimate.png', height: 50, width: 50,),
      title: 'About Vestimate',
      content: 'Version: 1.0\n'
              'Platform: ${getPlatformName()}\n\n'
              'The application was written purposefully for my parents, Veronica'
              'Sarfo who is a caterer, and my father Richard Kwabena Sefah who is a businessman.'
              'This application is written with the sole purpose of replacing the'
              'manual method of writing out estimates for their customers.\n\n'
              'Written by: Sefah Emmanuel Opoku Acheampong, QuinTek Inc.\n'
              'email: quinsefalloyd@gmail.com',
    );
  }

  String getPlatformName(){
    
    if(Platform.isAndroid) return 'Android';
    if(Platform.isIOS) return 'IOS';
    if(Platform.isLinux) return 'Linux';
    if(Platform.isWindows) return 'Windows';
    if(Platform.isMacOS) return 'MacOs';
    if(Platform.isFuchsia) return 'Fuchsia';

    return 'Other(unnamed)';
  }
}


class EditFirmDetailPage extends StatefulWidget {
  const EditFirmDetailPage({super.key});

  @override
  State<EditFirmDetailPage> createState() => _EditFirmDetailPageState();
}

class _EditFirmDetailPageState extends State<EditFirmDetailPage> {

  final _firmNameController = TextEditingController();
  final _aliasController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _emailController = TextEditingController();

  bool disableButton = true;

  EstimatesProvider? _estimatesProvider;
  EstimatesProvider get estimatesProvider => _estimatesProvider!;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _estimatesProvider = Provider.of<EstimatesProvider>(context, listen: false);


    _firmNameController.text = estimatesProvider.firmDetail.firmName!;
    _aliasController.text = estimatesProvider.firmDetail.alias!;
    _addressController.text = estimatesProvider.firmDetail.address!;
    _phoneNumberController.text = estimatesProvider.firmDetail.phoneNumber!;
    _emailController.text = estimatesProvider.firmDetail.email!;

    //todo: pass the previous information here and set to the textfield controller texts.
  }


  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _firmNameController.dispose();
    _aliasController.dispose();
    _addressController.dispose();
    _phoneNumberController.dispose();
    _emailController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(  
      margin: const EdgeInsets.all(3),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.deepPurple, width: 2),
        color: getThemeProvider(context).themeMap['modalSheetColor']
      ),

      child: Column(  
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          HeaderText('Edit Firm Detail', textColor: Colors.deepPurple.shade400),
          const CustomText('Please make sure you provide the correct information.', fontSize: 13,),

          const SizedBox(height: 8,),

          CustomTextField(
            controller: _firmNameController,
            hintText: 'Firm Name',
            useLabel: true,
            onChanged: checkFields,
          ),

          const SizedBox(height: 10,),

          CustomTextField(
            controller: _aliasController,
            hintText: 'Motto/Alias of your firm or business',
            useLabel: true,
            onChanged: checkFields,
          ),

          const SizedBox(height: 10,),

          CustomTextField(
            controller: _addressController,
            hintText: 'Location And Address',
            useLabel: true,
            onChanged: checkFields,
          ),

          const SizedBox(height: 10,),

          CustomTextField(
            controller: _phoneNumberController,
            keyboardType: TextInputType.number,
            hintText: 'Phone Number',
            useLabel: true,
            onChanged: checkFields,
          ),

          const SizedBox(height: 10,),

          CustomTextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            hintText: 'Email Address/Website',
            useLabel: true,
            onChanged: checkFields,
          ),

          const SizedBox(height: 12,),

          CustomButton.withText(
            'Save', 
            disable: disableButton,
            onPressed: handleSaveNewInfo,
            width: double.infinity,
          )
        ],

      ),
    );
  }

  void checkFields(String newValue) => setState(() {
    disableButton = _firmNameController.text.isEmpty || _addressController.text.isEmpty || _phoneNumberController.text.isEmpty;
  });

  void handleSaveNewInfo(){

    String firmName = _firmNameController.text;
    String alias = _aliasController.text;
    String address = _addressController.text;
    String phoneNumber = _phoneNumberController.text;
    String email = _emailController.text;

    //todo: do the saving process
    estimatesProvider.updateFirmDetail(
      firmName: firmName, 
      alias: alias,
      address: address, 
      phoneNumber: phoneNumber,
      email: email
    );

    Navigator.pop(context); //closes the modal bottom sheet

  }
}