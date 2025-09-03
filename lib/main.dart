import 'package:flutter/material.dart';
import 'package:googleapis/cloudsearch/v1.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:googleapis/sheets/v4.dart' as sheets;
import 'package:googleapis_auth/auth_io.dart';
import 'package:excel/excel.dart' as excel;
import 'dart:html' as html;

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: DailyParcelPage(),
      debugShowCheckedModeBanner: false, // Remove debug banner
      theme: ThemeData(
        primarySwatch: Colors.red, // Set primary color to red
        scaffoldBackgroundColor: Colors.white, // Set background color to white
        buttonTheme: const ButtonThemeData(
          buttonColor: Colors.red, // Set button color to red
          textTheme: ButtonTextTheme.primary,
        ),
      ),
    );
  }
}

class OrderData {
  late String orderNumber;
  late String referenceId;
  late String customerINN;
  late String customerName;
  late String id;
  late String amountCOD;
  late String phoneNumber;

  OrderData({
    required this.orderNumber,
    required this.referenceId,
    required this.customerINN,
    required this.customerName,
    required this.id,
    required this.amountCOD,
    required this.phoneNumber,
  });
}

class OrderDataDetails {
  late String orderNumber;
  late String referenceId;
  late String customerINN;
  late String customerName;
  late String id;
  late String amountCOD;
  late String phoneNumber;
  late String quantity;
  late String price;
  late String pricePerUnit;
  late String weight;
  late String originCountry;
  late String taxCode;
  late String ean13Code;

  OrderDataDetails({
    required this.orderNumber,
    required this.referenceId,
    required this.customerINN,
    required this.customerName,
    required this.id,
    required this.amountCOD,
    required this.phoneNumber,
    required this.quantity,
    required this.price,
    required this.pricePerUnit,
    required this.weight,
    required this.originCountry,
    required this.taxCode,
    required this.ean13Code,
  });
}

class OrderSoliqDetails {
  late String orderNumber;
  late String referenceId;
  late String customerINN;
  late String customerName;
  late String amountCOD;
  late String phoneNumber;
  late String name;
  late String description;
  late String quantity;
  late String price;
  late String pricePerUnit;
  late String weight;
  late String originCountry;
  late String taxCode;
  late String ean13Code;

  OrderSoliqDetails({
    required this.orderNumber,
    required this.referenceId,
    required this.customerINN,
    required this.customerName,
    required this.amountCOD,
    required this.phoneNumber,
    required this.name,
    required this.description,
    required this.quantity,
    required this.price,
    required this.pricePerUnit,
    required this.weight,
    required this.originCountry,
    required this.taxCode,
    required this.ean13Code,
  });
}

class DailyParcelPage extends StatefulWidget {
  const DailyParcelPage({super.key});

  @override
  _YourScreenState createState() => _YourScreenState();
}

class _YourScreenState extends State<DailyParcelPage> {
  late DateTime selectedDate;
  late DateTime fromDate;
  late DateTime toDate;
  int size = 200;
  String start2 = "";
  String? token;
  List<OrderData> draftOrderList =
      []; // Временный список для хранения данных одной страницы
  List<OrderData> orderList = [];
  List<OrderDataDetails> orderDataDetailsList = [];
  List<OrderSoliqDetails> orderSoliqDetailsList = [];
  bool isLoading = false; // Добавляем переменную состояния для загрузки
  bool isCompleted = false; // Новый флаг для завершения работы
  double progress = 0; // Переменная для хранения прогресса

  TextEditingController fromDateController = TextEditingController();
  TextEditingController toDateController = TextEditingController();

  TextEditingController fromTimeController = TextEditingController();
  TextEditingController toTimeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fromDate = DateTime.now();
    toDate = DateTime.now();
    fromTimeController.text = '00:00';
    toTimeController.text = '23:59';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Home Shop & Adl Shop',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.red,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: isLoading
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextField(
                      controller: fromTimeController,
                      decoration: const InputDecoration(
                        labelText: 'Начальное время',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.access_time),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: toTimeController,
                      decoration: const InputDecoration(
                        labelText: 'Конечное время',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.access_time),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: 200,
                      height: 6,
                      child: LinearProgressIndicator(
                        value: progress,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.red),
                        backgroundColor: Colors.grey.shade200,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      '${(progress * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(color: Colors.red, fontSize: 18),
                    ),
                  ],
                )
              : isCompleted
                  ? const Text(
                      'Работа успешно завершена!',
                      style: TextStyle(color: Colors.red, fontSize: 18),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.red),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                await _pickDateRange();
                                if (toDate != null) {
                                  _showTimePicker(context);
                                } else {
                                  print('Пользователь отменил выбор даты.');
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: Colors.red,
                              ),
                              child: const Text('Выбрать даты'),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                setState(() {
                                  isLoading = true;
                                  progress = 0;
                                });
                                orderList.clear();
                                orderDataDetailsList.clear();
                                orderSoliqDetailsList.clear();

                                token = await _getToken();
                                if (token != null) {
                                  await _processFirstRequest();
                                  _showOrderData();
                                } else {
                                  print('Не удалось получить токен.');
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: Colors.red,
                              ),
                              child: const Text('Отправить запрос'),
                            ),
                          ),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }

  Future<void> _pickDateRange() async {
    DateTimeRange? pickedRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: Colors.red,
            scaffoldBackgroundColor: Colors.white,
            appBarTheme: const AppBarTheme(
              color: Colors.red,
            ),
            colorScheme: const ColorScheme.light(
              primary: Colors.red,
              onPrimary: Colors.white,
              onSurface: Colors.red,
            ),
            buttonTheme: const ButtonThemeData(
              textTheme: ButtonTextTheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedRange == null) {
      return;
    }

    setState(() {
      fromDate = pickedRange.start;
      toDate = pickedRange.end;
    });
  }

  void _showTimePicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Установите время'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: fromTimeController,
                decoration: const InputDecoration(
                  labelText: 'Начальное время',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.access_time),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: toTimeController,
                decoration: const InputDecoration(
                  labelText: 'Конечное время',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.access_time),
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.red,
              ),
              child: const Text('Принять'),
            ),
          ],
        );
      },
    );
  }

  Future<String?> _getToken() async {
    const String url = 'https://gateway.fargo.uz/api/v1/authenticate';
    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'username': '946606005@fargo.uz',
        'password': '[2r7y1TVZ)tA',
        'remember_me': true,
      }),
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      return jsonData['data']['id_token'];
    } else {
      print('Ошибка при получении токена: ${response.statusCode}');
      return null;
    }
  }

  Future<void> _processFirstRequest() async {
    if (token == null) return;

    String formattedFromDate = _getFormattedDate(fromDate);
    String formattedToDate = _getFormattedDate(toDate);
    String fromDateTime = '$formattedFromDate ${fromTimeController.text}';
    String toDateTime = '$formattedToDate ${toTimeController.text}';
    //String fromDateTime = '$formattedFromDate 00:00';
    //String toDateTime = '$formattedToDate 23:59';

    const String baseUrl =
        'https://gateway.fargo.uz/api/v2/admin/orders?size=200&search_type=order_number&status=completed%2Cissued&historyStatuses=completed%2Cissued&customer_ids=510100986%2C1738496670&include_exception=false&use_solr=true&search_history=true';
    //'https://api-gateway.shipox.com/api/v2/admin/orders?size=200&page=0&search_type=order_number&historyStatuses=completed&customer_ids=510100986%2C1738496670&use_solr=true&search_history=true';

    int total = 1;
    int page = 0;

    while (page <= total / size) {
      final response = await http.get(
        Uri.parse(
            '$baseUrl&status_from_date_time=$fromDateTime&status_to_date_time=$toDateTime&page=$page'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final jsonData = json.decode(utf8.decode(response.bodyBytes));

        if (jsonData['data'] != null && jsonData['data']['list'] is List) {
          total = jsonData['data']['total'];

          for (var orderData in jsonData['data']['list']) {
            String orderNumber = orderData['order_number'].toString();
            String referenceId = orderData['reference_id'].toString();
            String phoneNumber = orderData['locations'][1]['phone'].toString();

            // Extract numeric part from customer name
            RegExp regExp = RegExp(r'\d+');
            String customerINN = orderData['customer']['name'].toString();
            String customerNumber =
                regExp.firstMatch(customerINN)?.group(0) ?? '';

            //String customerINN = orderData['customer']['name'].toString();
            String customerName =
                orderData['locations'][0]['contact_name'].toString();
            String id = orderData['id'].toString();
            String amountCOD = orderData['amount'].toString();
            draftOrderList.add(OrderData(
                orderNumber: orderNumber,
                referenceId: referenceId,
                customerINN: customerNumber,
                customerName: customerName,
                id: id,
                amountCOD: amountCOD,
                phoneNumber: phoneNumber));
            // Отладочная информация
            //print('Добавлено в список: Order Number: $orderNumber, Customer INN: $customerNumber');
          }
          // После обработки страницы добавляем черновые данные в основной список
          orderList.addAll(draftOrderList);
          draftOrderList.clear();
          print(
              'Успешный запрос! Total: $total, Page: $page, OrderList Length: ${orderList.length}');
        } else {
          print('Ошибка при выполнении запроса: ${response.statusCode}');
        }
      } else {
        print('Ошибка при отправке запроса: ${response.statusCode}');
      }

      //await Future.delayed(Duration(milliseconds: 500));
      page++;
      print("Page is: $page");
    }

    setState(() {});
    start2 = 'Все заказы успешно обработаны!';
    //isLoading = false; // Отключаем режим ожидания после обработки
    print(start2);

    if (start2 == 'Все заказы успешно обработаны!') {
      await _processOrderDetails();
    }
  }

  Future<void> _processOrderDetails() async {
    // Обработка заказов и обновление прогресса
    for (var i = 0; i < orderList.length; i++) {
      var orderData = orderList[i];
      await _fetchOrderDetails(
        orderData.orderNumber,
        orderData.referenceId,
        orderData.customerINN,
        orderData.customerName,
        orderData.id,
        orderData.amountCOD,
        orderData.phoneNumber,
      );

      // Обновление прогресса выполнения
      setState(() {
        progress = (i + 1) / orderList.length;
      });
    }
    print('Все детали заказов успешно обработаны');

    // Обработка дополнительных данных
    for (var orderDetails in orderDataDetailsList) {
      await _fetchSoliqDetails(orderDetails);
    }

    if (orderDataDetailsList.isNotEmpty) {
      print('Все запросы успешно обработаны!');
      _writeToGoogleSheets(orderSoliqDetailsList);
      await writeToExcel(orderSoliqDetailsList);
    } else {
      print('Нет данных для обработки.');
    }

    setState(() {
      isLoading = false;
      isCompleted = true;
    });
  }

  bool isDuplicate(OrderDataDetails orderDataDetail) {
    return orderDataDetailsList.any((existingDetail) =>
        existingDetail.orderNumber == orderDataDetail.orderNumber &&
        existingDetail.ean13Code == orderDataDetail.ean13Code &&
        existingDetail.quantity == orderDataDetail.quantity &&
        existingDetail.price == orderDataDetail.price);
  }

  Future<void> _fetchOrderDetails(
      String orderNumber,
      String referenceId,
      String customerINN,
      String customerName,
      String id,
      String amountCOD,
      String phoneNumber) async {
    //print('Fetching details for order $orderNumber');
    final response = await http.get(
      Uri.parse('https://gateway.fargo.uz/api/v1/admin/order/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);

      if (jsonData['status'] == 'success' && jsonData['data'] != null) {
        final data = jsonData['data'];

        if (data['boxes'] != null && data['boxes'] is List) {
          final boxes = data['boxes'] as List;

          for (var box in boxes) {
            if (box['line_items'] != null && box['line_items'] is List) {
              final lineItems = box['line_items'] as List;

              //OrderDataDetails? highestPriceItem;
              //double highestPricePerUnit = -1;

              for (var item in lineItems) {
                final pricePerUnit = double.tryParse(
                        item['price_per_unit']?.toString() ?? '0') ??
                    0;

                /*if (pricePerUnit > highestPricePerUnit) {
                highestPricePerUnit = pricePerUnit;
                highestPriceItem = OrderDataDetails(*/
                if (pricePerUnit > 0) {
                  final orderDataDetail = OrderDataDetails(
                    orderNumber: orderNumber,
                    referenceId: referenceId,
                    customerINN: customerINN,
                    customerName: customerName,
                    id: id,
                    amountCOD: amountCOD,
                    phoneNumber: phoneNumber,
                    quantity: item['quantity']?.toString() ?? '',
                    price: item['price']?.toString() ?? '',
                    pricePerUnit: item['price_per_unit']?.toString() ?? '',
                    weight: item['weight']?.toString() ?? '',
                    originCountry: item['origin_country']?.toString() ?? '',
                    taxCode: item['tax_code']?.toString() ?? '',
                    ean13Code: item['ean13_code']?.toString() ?? '',
                  );
                  if (!isDuplicate(orderDataDetail)) {
                    orderDataDetailsList.add(orderDataDetail);

                    //orderDataDetailsList.add(orderDataDetail);
                    //print('Данные добавлены в orderDataDetailsList: $orderDataDetail');
                  }
                }

                /*if (highestPriceItem != null) {
              orderDataDetailsList.add(highestPriceItem);
            }*/
              }
            }
          }

          print('Details fetched for order $orderNumber');
        } else {
          print(
              'Failed to fetch details for order $orderNumber: ${jsonData['status']}');
        }
      } else {
        print(
            'Failed to fetch details for order $orderNumber: ${response.statusCode}');
      }
      print(
          'Текущая длина orderDataDetailsList: ${orderDataDetailsList.length}');
    }
  }

  // test
  Future<void> _fetchSoliqDetails(OrderDataDetails orderDetails) async {
    final response = await http.get(
      Uri.parse(
          'https://tasnif.soliq.uz/api/cls-api/mxik/get/by-mxik?mxikCode=${orderDetails.ean13Code}&lang=uz_cyrl'),
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(utf8.decode(response.bodyBytes));

      if (jsonData['mxikCode'] != null) {
        String name = jsonData['subPositionName']?.toString() ?? '';
        String description = jsonData['packages'] != null &&
                jsonData['packages'] is List &&
                jsonData['packages'].isNotEmpty
            ? jsonData['packages'][0]['parentCode']?.toString() ?? ''
            : '';

        orderSoliqDetailsList.add(OrderSoliqDetails(
          orderNumber: orderDetails.orderNumber,
          referenceId: orderDetails.referenceId,
          customerINN: orderDetails.customerINN,
          customerName: orderDetails.customerName,
          amountCOD: orderDetails.amountCOD,
          phoneNumber: orderDetails.phoneNumber,
          name: name,
          description: description,
          quantity: orderDetails.quantity,
          price: orderDetails.price,
          pricePerUnit: orderDetails.pricePerUnit,
          weight: orderDetails.weight,
          originCountry: orderDetails.originCountry,
          taxCode: orderDetails.taxCode,
          ean13Code: orderDetails.ean13Code,
        ));

        print(
            'Soliq details fetched for EAN13 Code: ${orderDetails.ean13Code}');
      } else {
        print(
            'No Soliq details found for EAN13 Code: ${orderDetails.ean13Code}');
      }
    } else {
      print(
          'Failed to fetch Soliq details for EAN13 Code: ${response.statusCode}');
    }
    print(
        'Текущая длина orderSoliqDetailsList: ${orderSoliqDetailsList.length}');
  }

  String _getFormattedDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  // Метод для отображения данных заказов
  // Метод для отображения данных заказов
  void _showOrderData() {
    // Проверим, есть ли данные в orderList
    print('Total Orders: ${orderList.length}');

    // Здесь можно использовать orderList для отображения данных на экране
    for (var orderData in orderList) {
      print(
          'Order Number: ${orderData.orderNumber}, Customer Name: ${orderData.customerName}');
    }
    // Вывести количество order_number
    var orderNumbers =
        orderList.map((orderData) => orderData.orderNumber).toSet();
    print('Count Order Numbers: ${orderNumbers.length}');
  }

  Future<void> writeToExcel(
      List<OrderSoliqDetails> orderSoliqDetailsList) async {
    var excel1 = excel.Excel.createExcel();
    var sheet = excel1['Sheet1'];

    // Добавляем заголовки
    sheet.appendRow([
      excel.TextCellValue('Order number (Fargo)'),
      excel.TextCellValue('Order number (Komitent)'),
      excel.TextCellValue('Inn Komitenta'),
      excel.TextCellValue('Komitent'),
      excel.TextCellValue('IKPU'),
      excel.TextCellValue('Pcs (Количество)'),
      excel.TextCellValue('Nazvanie tovara'),
      excel.TextCellValue('izmerenie'),
      excel.TextCellValue('Код маркируемого товара'),
      excel.TextCellValue('Summa'),
      excel.TextCellValue('NDS'),
      excel.TextCellValue('phoneNumber'),
    ]);

    // Добавляем данные в ячейки
    for (var orderDetails in orderSoliqDetailsList) {
      sheet.appendRow([
        excel.TextCellValue(orderDetails.orderNumber),
        excel.TextCellValue(orderDetails.referenceId),
        excel.TextCellValue(orderDetails.customerINN),
        excel.TextCellValue(orderDetails.customerName),
        excel.TextCellValue(orderDetails.ean13Code),
        excel.TextCellValue(orderDetails.quantity),
        excel.TextCellValue(orderDetails.name),
        excel.TextCellValue(orderDetails.description),
        excel.TextCellValue(orderDetails.originCountry),
        excel.TextCellValue(orderDetails.pricePerUnit),
        excel.TextCellValue(orderDetails.taxCode),
        excel.TextCellValue(orderDetails.phoneNumber),
      ]);
    }

    var fileBytes = excel1.save();
    if (fileBytes != null) {
      // Сохраняем файл
      final blob = html.Blob([fileBytes],
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..target = 'blank'
        ..download = 'Dostavka_Kassa.xlsx';
      anchor.click();
      html.Url.revokeObjectUrl(url);

      print('Файл XLSX успешно создан и скачан.');
    } else {
      print('Ошибка при создании файла Excel.');
    }
  }

  Future<void> _writeToGoogleSheets(
      List<OrderSoliqDetails> orderSoliqDetailsList) async {
    try {
      // Загрузка учетных данных для аутентификации в Google Sheets
      var credentials = ServiceAccountCredentials.fromJson({
        "type": "service_account",
        "project_id": "report-404001",
        "private_key_id": "cd13902833be33c94477b58deda7c040a09a410a",
        "private_key":
            "-----BEGIN PRIVATE KEY-----\nMIIEugIBADANBgkqhkiG9w0BAQEFAASCBKQwggSgAgEAAoIBAQCMQ20P3gKahqLp\n2J57HpPwb2IUjIsRAot8C3th8SwIuzeDByM2UqDuBCnDU+V/qwA00salnR2Sc9yI\nj4d3d696UgzF0VSBHr9DXeHvlaKObEcg1Ogu9z+btBQsD+GQJI2gpuXrRrMZ8WY3\nTNlPQSzgxlElshrJ57Fh3ZV4CPMCW/iFDEYzZ9UCjUbQgJt46m3Rlq8ZOT0nua4U\nS7+9MZ5pZvBBcTIPgjA+IRndd1yL2Ec9+pBj/CNGxxMj6xIspg/4eeo5OW627NlK\niKPKc+LQUzOxXPPll7Rtip4JQ0nJzMo9Fxd11JXJ69jbFoSitIbOeNsKzmlSrwAj\nc+WrUvvPAgMBAAECgf8I246HnKg4GfMv0VOGHZLkxs6VfZ/1SF6GoYhT0bx2Jgcw\nvxf6K5L+H5qDkJ4YRzQ8Ib4UYgJRZ/+v9WBuAEuUmJngjtecpSnEQf7X98XMOLTv\n3dd2dSa52SVs+D5xBoiVx0m9vI6S6iu0/Pq8MTbO+wx6KkUxevA4vfAyebOJnS1O\nZON5uvaLQwYzePJBcpF3k654Bp/tm3VdHWeF03ua22JGZO/wt0z3IKSClp/aOum5\nuRNY8nobmB3L+X96sukmBqeg0EzXVAGEkvrS9WzQ/3+8Dlog8rX7E/89CS3ffBPP\nQWlVSwkwQYXip271MMQuyg4+HKjBhOvXCURNbvECgYEAwkcOFeaXlRM4IbnTa1rG\nYKZH2CZd3iWx8YCpyCHPjef/P24CImhqsgC1PRucZDGbZHj5ne9a785yCpzUAgoD\nTshlkYevnmT1WzImz6Be3XO/2D5tjB3ExkphJb8rqRgxuLjtlY9QwK9wCxEjNIPD\nwOLwihUcNBeyA/zGAhlaRP8CgYEAuNNM6xts7w4UuXhg9RVD3wQPyQdTSp9YtR5Z\nGmBPgHF3tAPP/Sifjdehk1H9yci/R8LZ3t3WICAcsylHLeV0/ap7v9G1LOEW8gSj\n2Gplh5p+h0UyptWLkuSGMUw19pdCH1Sp90JJNGetPQkgaL33x+1Keq5sgTgprzSM\nhx1ROTECgYBhwP8FZhG/oPwNfEM1MWfAGersh+GTdcQjkGndmaWl8aYtdFz+kyuc\nhV6scMgwYgWeeIChR16qa2ZWkLLck802Rv9USsHDIWmTiZidwEP7idJuLHtSlWf9\nnk9jft2pJ9Nc7zAcoRAw5BWse+MK+YH1/DqsQBMA4ytfdkDrrXYOYQKBgCMI8tCy\nTzD1g1oxBngOwuHYfEGIIPLJR+B1U0CbtxZK6/z0qA1+ENirYlZxuWDxq8inl/MW\nLAvE6ovPrE137HhVQ8X1s5lBRb80v/Y7HOnakFeF93cGjcGXjhR0NNp8i60yuFFF\ngGjtqjoiq8EPGZQNWAvvWmQYSFaM6IKIPShRAoGAI8kJPv/ol5RWPMLJciiqzdmc\nK47canIOpydSgIcWBiIjMGOO007cuKm4o6b/h+G34zyYKfwGu4tJl8TnDI4y6eWu\nBJWV2VDn9zOKy1WJ6FfnbYesFHILTxJEwmK65cPRFZUfj0KXcCc9Q9PqIA5s9S6d\nLoA9BMo4afvNcz7UB/k=\n-----END PRIVATE KEY-----\n",
        "client_email": "dailyreports@report-404001.iam.gserviceaccount.com",
        "client_id": "117568970711635332508",
        "auth_uri": "https://accounts.google.com/o/oauth2/auth",
        "token_uri": "https://oauth2.googleapis.com/token",
        "auth_provider_x509_cert_url":
            "https://www.googleapis.com/oauth2/v1/certs",
        "client_x509_cert_url":
            "https://www.googleapis.com/robot/v1/metadata/x509/dailyreports%40report-404001.iam.gserviceaccount.com",
        "universe_domain": "googleapis.com"
      });

      // Определение области и создание клиента
      var scopes = [sheets.SheetsApi.spreadsheetsScope];
      var client = await clientViaServiceAccount(credentials, scopes);

      // Идентификатор таблицы Google Sheets и диапазон для записи данных
      var spreadsheetId = '1L2nRbeWOO_G_hsf9I-HktzXH7SmHv-v6U28-co-tz3o';
      var range = 'Sheet1!A2:M';

      // Очистка данных в указанном диапазоне
      await sheets.SheetsApi(client).spreadsheets.values.clear(
            sheets.ClearValuesRequest(),
            spreadsheetId,
            range,
          );

      // Создание 2D-списка для записи данных
      var values = orderSoliqDetailsList
          .map((orderDetails) => [
                orderDetails.orderNumber,
                orderDetails.referenceId,
                orderDetails.customerINN,
                orderDetails.customerName,
                orderDetails.ean13Code,
                orderDetails.quantity,
                orderDetails.name,
                orderDetails.description,
                //orderDetails.quantity,
                //orderDetails.price,
                //orderDetails.weight,
                orderDetails.originCountry,
                //orderDetails.amountCOD,
                orderDetails.pricePerUnit,
                orderDetails.taxCode,
                orderDetails.phoneNumber,
                //orderDetails.ean13Code,
              ])
          .toList();

      // Создаем объект для обновления значений
      var updateValues = sheets.ValueRange(values: values);

      // Передаем данные в таблицу Google Sheets
      await sheets.SheetsApi(client).spreadsheets.values.append(
            updateValues,
            spreadsheetId,
            range,
            valueInputOption: 'RAW',
            insertDataOption: 'INSERT_ROWS',
          );

      print('Данные успешно записаны в Google Sheets.');
      setState(() {
        isLoading = false; //otkluchaem rejim ojidaniya
        isCompleted = true; // Устанавливаем флаг завершения работы
      });
    } catch (e) {
      print('Ошибка при отправке данных в Google Sheets: $e');
    }
  }
}
