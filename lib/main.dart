import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'flower.dart';
import 'api.dart';
import 'database.dart';
import 'database_platform.dart'
    if (dart.library.html) 'database_platform_web.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDatabase();
  runApp(const BloomApp());
}

final ShopDatabase shop = ShopDatabase();
const whatsapp = 'https://wa.me/9647851138420';
Future<void> openLink(BuildContext context, String url) async {
  try {
    if (await launchUrl(Uri.parse(url), mode: LaunchMode.platformDefault))
      return;
  } catch (_) {}
  if (context.mounted)
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open link. Please try again.')),
    );
}

class ContactPanel extends StatelessWidget {
  const ContactPanel({super.key});
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Visit Hala Flowers',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Text(
            'Delivery available • Contact us to confirm fees and availability.',
          ),
          const Text(
            'Cash on delivery or pickup. Other payment options can be arranged with the shop.',
          ),
          const Text('+964 785 113 8420'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => openLink(context, whatsapp),
                icon: const Icon(Icons.chat),
                label: const Text('WhatsApp'),
              ),
              OutlinedButton.icon(
                onPressed: () => openLink(
                  context,
                  'https://www.instagram.com/hala_flower.cafe/',
                ),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Instagram'),
              ),
              OutlinedButton.icon(
                onPressed: () => openLink(
                  context,
                  'https://maps.app.goo.gl/cDCs7E87kfDdNYLY8',
                ),
                icon: const Icon(Icons.location_on_outlined),
                label: const Text('Location'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class BloomApp extends StatelessWidget {
  const BloomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hala Flowers',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xffa44c6a),
        scaffoldBackgroundColor: const Color(0xfffff8f5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xfffff8f5),
          foregroundColor: Color(0xff633348),
        ),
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
  String search = '';
  String normalize(String value) =>
      value.trim().toLowerCase().replaceAll('’', "'");
  String filter = 'All';
  int cartCount = 0;

  @override
  void initState() {
    super.initState();
    refreshCartCount();
  }

  Future<void> refreshCartCount() async {
    try {
      final rows = await shop.getCart();
      int count = 0;
      for (final row in rows) {
        count += row['quantity'] as int;
      }
      if (mounted) setState(() => cartCount = count);
    } catch (e) {
      debugPrint('Cart database: $e');
    }
  }

  void searchFlower(String value) async {
    final query = value.trim();
    if (query.isEmpty) return;
    Flower? match;
    for (final flower in flowers) {
      if (normalize(flower.name) == normalize(query) ||
          normalize(flower.article) == normalize(query)) {
        match = flower;
        break;
      }
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailsPage(flower: match, query: query),
      ),
    );
    await refreshCartCount();
  }

  @override
  Widget build(BuildContext context) {
    final visible = flowers
        .where(
          (flower) =>
              (normalize(flower.name).contains(normalize(search)) ||
                  normalize(flower.article).contains(normalize(search))) &&
              (filter == 'All' ||
                  (filter == 'Available'
                      ? flower.available
                      : !flower.available)),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.local_florist_outlined, color: Color(0xffa44c6a)),
            SizedBox(width: 8),
            Text('Hala Flowers', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Shopping cart',
            icon: Badge(
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartPage()),
              );
              await refreshCartCount();
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 720;
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: const Color(0xfff3dce3),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'FLOWER SHOP',
                                  style: TextStyle(
                                    fontSize: 12,
                                    letterSpacing: 2,
                                    color: Color(0xff633348),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Make someone’s day bloom.',
                                  style: TextStyle(
                                    fontSize: wide ? 34 : 24,
                                    height: 1.15,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xff633348),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Discover flowers, care tips and gifts for every occasion.',
                                ),
                              ],
                            ),
                          ),
                          ...[
                            const SizedBox(width: 20),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.asset(
                                'assets/bouquet.jpg',
                                width: wide ? 210 : 90,
                                height: wide ? 148 : 120,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: TextField(
                        onChanged: (value) => setState(() => search = value),
                        onSubmitted: searchFlower,
                        decoration: InputDecoration(
                          hintText: 'Search flowers or look up a new type',
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.travel_explore),
                            tooltip: 'Search Wikipedia',
                            onPressed: search.trim().isEmpty
                                ? null
                                : () => searchFlower(search),
                          ),
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 6, 18, 8),
                      child: Row(
                        children: [
                          const Text(
                            'Shop flowers',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Wrap(
                        spacing: 8,
                        children: [
                          for (final option in [
                            'All',
                            'Available',
                            'Not available',
                          ])
                            ChoiceChip(
                              label: Text(option),
                              selected: filter == option,
                              onSelected: (_) =>
                                  setState(() => filter = option),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (visible.isEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Text(
                            'No catalogue match. Press Enter or tap the globe to search Wikipedia.',
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: wide
                              ? 4
                              : (constraints.maxWidth < 340 ? 1 : 2),
                          mainAxisExtent: wide ? 310 : 245,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => FlowerCard(
                            flower: visible[index],
                            onReturn: refreshCartCount,
                          ),
                          childCount: visible.length,
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: ContactPanel(),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class FlowerCard extends StatelessWidget {
  final Flower flower;
  final VoidCallback onReturn;
  const FlowerCard({super.key, required this.flower, required this.onReturn});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  DetailsPage(flower: flower, query: flower.article),
            ),
          );
          onReturn();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Image.asset(
                flower.image,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Text(
                flower.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Text(
                flower.available
                    ? 'Available · ${flower.price} IQD / stem'
                    : 'Not available',
                style: TextStyle(
                  color: flower.available
                      ? const Color(0xff287547)
                      : const Color(0xffa54755),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailsPage extends StatefulWidget {
  final Flower? flower;
  final String query;
  const DetailsPage({super.key, required this.flower, required this.query});

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  Map<String, dynamic> information = {};
  bool loading = true;
  bool apiFailed = false;
  bool saving = false;
  int added = 0;

  @override
  void initState() {
    super.initState();
    getInformation();
  }

  Future<void> getInformation() async {
    setState(() {
      loading = true;
      apiFailed = false;
    });
    try {
      final result = await FlowerApi().getData(
        widget.flower?.article ?? widget.query,
      );
      if (!mounted) return;
      setState(() {
        information = result;
        loading = false;
      });
    } catch (e) {
      debugPrint('Flower API: $e');
      if (!mounted) return;
      setState(() {
        loading = false;
        apiFailed = true;
      });
    }
  }

  Future<void> addToCart() async {
    final flower = widget.flower;
    if (flower == null || !flower.available || saving) return;
    setState(() => saving = true);
    try {
      await shop.add(flower);
      if (!mounted) return;
      setState(() {
        added++;
        saving = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${flower.name} added to cart.')));
    } catch (e) {
      debugPrint('Cart database: $e');
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save to SQLite. Try again.')),
      );
    }
  }

  Widget section(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final flower = widget.flower;
    final title =
        flower?.name ?? (information['title'] as String? ?? widget.query);
    final imageUrl = information['thumbnail']?['source'] as String?;
    final sourceUrl = information['fullurl'] as String?;
    final imageName = information['pageimage'] as String?;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Shopping cart',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartPage()),
            ),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (flower != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    flower.image,
                    height: 280,
                    fit: BoxFit.cover,
                  ),
                ),
              if (flower == null && imageUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.network(
                    imageUrl,
                    height: 280,
                    fit: BoxFit.contain,
                    errorBuilder: (_, error, stack) => Padding(
                      padding: const EdgeInsets.all(16),
                      child: TextButton(
                        onPressed: () => openLink(context, imageUrl),
                        child: const Text('Open reference photo in browser'),
                      ),
                    ),
                  ),
                ),
              if (flower == null && !loading && imageUrl == null)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No reference photo found.'),
                ),
              if (flower == null && imageName != null)
                TextButton(
                  onPressed: () => openLink(
                    context,
                    'https://commons.wikimedia.org/wiki/File:${Uri.encodeComponent(imageName.replaceAll(' ', '_'))}',
                  ),
                  child: const Text('Reference photo credit and license'),
                ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                flower?.available == true
                    ? 'Available · ${flower!.price} IQD / stem'
                    : 'Not available',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: flower?.available == true
                      ? const Color(0xff287547)
                      : const Color(0xffa54755),
                ),
              ),
              if (flower == null)
                const Text(
                  'Wikipedia reference only. Confirm any special order with the shop.',
                ),
              if (flower?.available == true) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: saving ? null : addToCart,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(saving ? 'Saving...' : 'Add to cart'),
                ),
                if (added > 0)
                  TextButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartPage()),
                    ),
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: const Text('View cart'),
                  ),
              ],
              const SizedBox(height: 20),
              if (flower != null) ...[
                section('How to care', flower.care),
                section('Blooming season', flower.season),
                section(
                  'Estimated vase life',
                  '${flower.life}. Freshness depends on handling and temperature.',
                ),
                section('Pairs well with', flower.pairing),
                section('Gift occasions', flower.occasion),
              ],
              const Text(
                'About this flower',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              if (loading)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (apiFailed)
                const Text(
                  'No Wikipedia information available. Check your connection or spelling.',
                )
              else ...[
                Text(information['extract']?.toString() ?? ''),
                if (sourceUrl != null)
                  TextButton(
                    onPressed: () => openLink(context, sourceUrl),
                    child: Text(
                      'Wikipedia: ${information['title']} • source and license',
                    ),
                  ),
              ],
              TextButton(
                onPressed: loading ? null : getInformation,
                child: const Text('Refresh information'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CartPage extends StatefulWidget {
  const CartPage({super.key});
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<Map<String, Object?>> items = [];
  bool loading = true;
  bool failed = false;
  String delivery = 'Delivery';
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> loadCart() async {
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      final rows = await shop.getCart();
      if (!mounted) return;
      setState(() {
        items = rows;
        loading = false;
      });
    } catch (e) {
      debugPrint('Cart database: $e');
      if (!mounted) return;
      setState(() {
        failed = true;
        loading = false;
      });
    }
  }

  Future<void> changeQuantity(String name, int quantity) async {
    setState(() => loading = true);
    try {
      await shop.setQuantity(name, quantity);
    } catch (e) {
      debugPrint('Cart database: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not update cart.')));
    }
    if (mounted) await loadCart();
  }

  int getTotal() {
    int total = 0;
    for (final item in items) {
      total += (item['price'] as int) * (item['quantity'] as int);
    }
    return total;
  }

  void requestOrder() {
    if (items.isEmpty) return;
    final customer = nameController.text.trim();
    final phone = phoneController.text.trim();
    final address = addressController.text.trim();
    if (customer.isEmpty ||
        phone.isEmpty ||
        (delivery == 'Delivery' && address.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your name, phone and delivery address.'),
        ),
      );
      return;
    }
    final lines = items
        .map((item) {
          final price = item['price'] as int;
          final quantity = item['quantity'] as int;
          return "${item['name']} x $quantity — ${price * quantity} IQD";
        })
        .join('\n');
    final message =
        'Hello Hala Flowers! I would like to request:\n$lines\n'
        'Subtotal: ${getTotal()} IQD\nName: $customer\nPhone: $phone\n'
        'Method: $delivery\n${delivery == 'Delivery' ? 'Address: $address\n' : ''}'
        'Payment: Cash\nPlease confirm stock, delivery fee and total.';
    // Opens a draft. The customer must press Send in WhatsApp.
    openLink(context, '$whatsapp?text=${Uri.encodeComponent(message)}');
  }

  Widget cartItem(Map<String, Object?> item) {
    final name = item['name'] as String;
    final quantity = item['quantity'] as int;
    final price = item['price'] as int;
    final flower = flowers.firstWhere((flower) => flower.name == name);
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                flower.image,
                width: 70,
                height: 76,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  Text('$price IQD / stem'),
                  Text('Line total: ${price * quantity} IQD'),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      IconButton(
                        tooltip: 'Decrease quantity',
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => changeQuantity(name, quantity - 1),
                      ),
                      Text('$quantity'),
                      IconButton(
                        tooltip: 'Increase quantity',
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => changeQuantity(name, quantity + 1),
                      ),
                      IconButton(
                        tooltip: 'Remove item',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => changeQuantity(name, 0),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping cart')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : failed
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not open the SQLite cart.'),
                  const Text('Use one tab and reload if necessary.'),
                  TextButton(onPressed: loadCart, child: const Text('Retry')),
                ],
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (items.isEmpty) ...[
                      const SizedBox(height: 60),
                      const Icon(Icons.shopping_bag_outlined, size: 64),
                      const Center(child: Text('Your cart is empty')),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Continue shopping'),
                      ),
                    ] else ...[
                      for (final item in items) cartItem(item),
                      const SizedBox(height: 14),
                      Text(
                        'Subtotal: ${getTotal()} IQD',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text('Delivery fee is confirmed by the shop.'),
                      const Divider(height: 32),
                      const Text(
                        'Order details',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      DropdownButton<String>(
                        value: delivery,
                        items: ['Delivery', 'Pickup']
                            .map(
                              (v) => DropdownMenuItem(value: v, child: Text(v)),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => delivery = v);
                        },
                      ),
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Full name',
                        ),
                      ),
                      TextField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone number',
                        ),
                      ),
                      if (delivery == 'Delivery')
                        TextField(
                          controller: addressController,
                          decoration: const InputDecoration(
                            labelText: 'Delivery address',
                          ),
                        ),
                      const SizedBox(height: 14),
                      Text(
                        delivery == 'Delivery'
                            ? 'Payment: cash on delivery'
                            : 'Payment: cash on pickup',
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: requestOrder,
                        icon: const Icon(Icons.chat),
                        label: const Text('Request order via WhatsApp'),
                      ),
                      const Text(
                        'Review the message and press Send in WhatsApp. The shop must confirm the order. No online payment is processed.',
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}
