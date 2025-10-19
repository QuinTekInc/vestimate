

class Estimate{

  String? name;
  DateTime? dateCreated;
  DateTime? lastEdited;
  double totalEstimateAmount;

  List<EstimateItem>? items;

  Estimate({
    this.name, 
    this.dateCreated, 
    this.lastEdited, 
    this.totalEstimateAmount = 0, 
    this.items,
  });

  factory Estimate.fromMap(Map<String, dynamic> jsonMap){

    String estimateName = jsonMap['name'];
    DateTime? dateCreated = DateTime.tryParse(jsonMap['dateCreated']);
    DateTime? lastEdited = DateTime.tryParse(jsonMap['lastEdited']);
    double totalAmount = jsonMap['totalAmount'] ?? 0;

    List<dynamic> itemsMapList = jsonMap['items'];

    List<EstimateItem> estimateItems = itemsMapList.map((itemMap) => EstimateItem.fromMap(itemMap))
                                      .toList();
    
    return Estimate(
      name: estimateName,
      dateCreated: dateCreated,
      lastEdited:  lastEdited,
      totalEstimateAmount: totalAmount,
      items: estimateItems,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name!,
    'dateCreated': dateCreated.toString(),
    'lastEdited': lastEdited.toString(),
    'totalAmount': totalEstimateAmount,
    'items': items!.map((item) => item.toMap()).toList()
  };
  
}

class EstimateItem{

  String? itemName;
  QuantityType? qtype;
  int? quantity;
  double? price;
  double amount = 0;
  bool checked;

  //constructor
  EstimateItem({
    this.itemName,
    this.qtype,
    this.quantity= 0,
    this.price = 0,
    this.checked = false
  }){
    //body of the constructor
    amount = quantity! * price!;
  }


  factory EstimateItem.fromMap(Map<String, dynamic> jsonMap){
    return EstimateItem(
      itemName: jsonMap['itemName'],
      quantity: jsonMap['quantity'],
      qtype: QuantityType.fromString(jsonMap['qtype']),
      price: jsonMap['price'],
      checked: jsonMap['checked'] ?? false
    );
  }


  Map<String, dynamic> toMap() => {
    'itemName': itemName!,
    'quantity': quantity,
    'qtype': qtype.toString(),
    'price': price,
    'checked': checked
  };

}


enum QuantityType{
  piece('pc(s)'),
  yard('yds'),
  pack('pkt(s)'),
  boundle('bndl(s)'),
  carton('ctn'),
  coil('coil(s)'),
  sac('sac(s)'),
  boxes('box(es)'),
  bags('bag(s)'),
  service('srvc(s)');

  final String qtypeString;
  const QuantityType(this.qtypeString);

  factory QuantityType.fromString(String qtypeString){
    
    for(QuantityType qtype in QuantityType.values){

      if(qtypeString == 'piece(s)' || qtypeString =='pack(s)' || qtypeString == 'service(s)'){
        return qtype;
      }

      if(qtype.toString() == qtypeString) return qtype;
    }

    throw Exception("'$qtypeString' invalid qtype string.");
  }

  @override
  String toString() => qtypeString;

}


class FirmDetail{

  String? firmName; 
  String? alias;
  String? address;
  String? phoneNumber;
  String? email;

  FirmDetail({required this.firmName, this.alias, required this.address, required this.phoneNumber, this.email});

  factory FirmDetail.fromMap(Map<String, dynamic> jsonMap){
    return FirmDetail(
      firmName: jsonMap['firmName'], 
      alias: jsonMap['alias'],
      address: jsonMap['address'], 
      phoneNumber:jsonMap['phoneNumber'],
      email: jsonMap['email'],
    );
  }

  Map<String, String> toMap() =>{
    'firmName': firmName!,
    'alias': alias!,
    'address': address!,
    'phoneNumber': phoneNumber!,
    'email': email!,
  };

}