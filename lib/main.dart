import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.init();
  runApp(const RealEstateApp());
}

class RealEstateApp extends StatelessWidget {
  const RealEstateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MASPET',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _currency = NumberFormat.currency(symbol: '\$ ', decimalDigits: 2);
  final double rate = 36.0; // $36 per sqm

  List<String> imageUrls = [];
  bool isLoadingImages = true;
  String? imageError;

  @override
  void initState() {
    super.initState();
    _fetchImagesFromStorage();
  }

  Future<void> _fetchImagesFromStorage() async {
    try {
      final storage = SupabaseConfig.client.storage.from('mas-property-images');
      final url1 = storage.getPublicUrl('stand1.jpg');
      final url2 = storage.getPublicUrl('stand2.jpg');

      setState(() {
        imageUrls = [url1, url2];
        isLoadingImages = false;
      });
    } catch (e) {
      setState(() {
        imageError = 'Failed to load images: $e';
        isLoadingImages = false;
      });
    }
  }

  List<Map<String, dynamic>> _buildTableData() {
    const areas = <int>[212, 225, 250, 300, 360, 400, 450];
    return areas.map((area) {
      final price = area * rate;
      final deposit = price * 0.30;
      final remainder = price - deposit;
      final m12 = remainder / 12.0;
      final m24 = m12 / 2.0;
      final m36 = m12 / 3.0;
      return {
        'option': areas.indexOf(area) + 1,
        'area': area,
        'price': price,
        'deposit': deposit,
        'm12': m12,
        'm24': m24,
        'm36': m36,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final rows = _buildTableData();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Image.network('https://pxnjdwmbivjoohqgdmzm.supabase.co/storage/v1/object/public/mas-property-images/maslogo.png', height: 40),
            const SizedBox(width: 12),
    
          ],
        ),
        centerTitle: false,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final maxContentWidth = 1100.0;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxContentWidth),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      elevation: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Own your dream stand in Upper Rangemore, Bulawayo — serviced with water and electricity. Limited stands available. Price calculated at \$36 per square metre.',
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (isLoadingImages)
                      const Center(child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: CircularProgressIndicator(),
                      ))
                    else if (imageError != null)
                      Center(
                        child: Text(
                          imageError!,
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        alignment: WrapAlignment.center,
                        children: imageUrls.map((url) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SizedBox(
                              width: isWide ? 420 : constraints.maxWidth,
                              height: 240,
                              child: Image.network(
                                url,
                                fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => Container(
                                  color: Colors.grey.shade200,
                                  alignment: Alignment.center,
                                  child: const Icon(Icons.broken_image),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                    const SizedBox(height: 24),

                    Card(
                      elevation: 1,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.all(8),
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Option')),
                            DataColumn(label: Text('Area (sqm)')),
                            DataColumn(label: Text('Price @36USD/sqm')),
                            DataColumn(label: Text('Deposit (30%)')),
                            DataColumn(label: Text('12 months')),
                            DataColumn(label: Text('24 months')),
                            DataColumn(label: Text('36 months')),
                          ],
                          rows: rows.map((r) {
                            return DataRow(cells: [
                              DataCell(Text('${r['option']}')),
                              DataCell(Text('${r['area']}')),
                              DataCell(Text(_currency.format(r['price']))),
                              DataCell(Text(_currency.format(r['deposit']))),
                              DataCell(Text(_currency.format(r['m12']))),
                              DataCell(Text(_currency.format(r['m24']))),
                              DataCell(Text(_currency.format(r['m36']))),
                            ]);
                          }).toList(),
                        ),
                      ),
                    ),

                     Card(
                      elevation: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Email: maspetproperties@gmail.com         Contact: +263 787372419      +263 775719678',
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    const SizedBox(height: 32),

                    Center(
                      child: Text(
                        'Prices are indicative and subject to change. Terms & conditions apply.',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                    Center(
                      child: Padding(padding: const EdgeInsets.all(16),
                      child: Text(
                        'Copyright © Maspet Country Cottages.Ltd 2025.',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                    )
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}