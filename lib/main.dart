import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _green = Color(0xFF4CAF50);
const _lime = Color(0xFFAEEA00);
const _ink = Color(0xFF18231B);
const _muted = Color(0xFF6F7B72);
const _surface = Color(0xFFF6F8F4);

void main() {
  runApp(const BestBeforeApp());
}

enum ItemCategory { fridge, freezer, pantry }
enum ItemStatus { active, used, wasted }
enum AppSection { home, add, stats, settings }

class PantryItem {
  PantryItem({required this.id, required this.name, required this.category, required this.quantity, required this.expiryDate, this.status = ItemStatus.active, this.price = 0});
  final String id;
  String name;
  ItemCategory category;
  int quantity;
  DateTime expiryDate;
  ItemStatus status;
  double price;

  int get daysLeft {
    final today = DateUtils.dateOnly(DateTime.now());
    return DateUtils.dateOnly(expiryDate).difference(today).inDays;
  }

  PantryItem copyWith({String? name, ItemCategory? category, int? quantity, DateTime? expiryDate, ItemStatus? status, double? price}) => PantryItem(id: id, name: name ?? this.name, category: category ?? this.category, quantity: quantity ?? this.quantity, expiryDate: expiryDate ?? this.expiryDate, status: status ?? this.status, price: price ?? this.price);
}

class BestBeforeApp extends StatefulWidget {
  const BestBeforeApp({super.key});
  @override
  State<BestBeforeApp> createState() => _BestBeforeAppState();
}

class _BestBeforeAppState extends State<BestBeforeApp> {
  late SharedPreferences _preferences;
  bool _ready = false;
  bool _showOnboarding = true;
  ThemeMode _themeMode = ThemeMode.light;
  AppSection _section = AppSection.home;
  int _onboardingPage = 0;
  String? _selectedItemId;
  int _notificationLeadDays = 3;
  final List<PantryItem> _items = [];
  final GlobalKey<ScaffoldMessengerState> _messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    _preferences = await SharedPreferences.getInstance();
    _showOnboarding = !(_preferences.getBool('onboarding_complete') ?? false);
    _notificationLeadDays = _preferences.getInt('notification_lead_days') ?? 3;
    final savedTheme = _preferences.getString('theme_mode') ?? 'light';
    _themeMode = switch (savedTheme) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
    _seedItems();
    if (mounted) setState(() => _ready = true);
  }

  void _seedItems() {
    final now = DateUtils.dateOnly(DateTime.now());
    _items
      ..clear()
      ..addAll([
        PantryItem(id: 'spinach', name: 'Baby spinach', category: ItemCategory.fridge, quantity: 1, expiryDate: now, price: 3.50),
        PantryItem(id: 'yogurt', name: 'Greek yogurt', category: ItemCategory.fridge, quantity: 2, expiryDate: now.add(const Duration(days: 2)), price: 5.80),
        PantryItem(id: 'bread', name: 'Sourdough bread', category: ItemCategory.pantry, quantity: 1, expiryDate: now.add(const Duration(days: 5)), price: 4.25),
        PantryItem(id: 'berries', name: 'Frozen berries', category: ItemCategory.freezer, quantity: 1, expiryDate: now.add(const Duration(days: 13)), price: 7.90),
        PantryItem(id: 'rice', name: 'Jasmine rice', category: ItemCategory.pantry, quantity: 1, expiryDate: now.add(const Duration(days: 45)), price: 9.40),
      ]);
  }

  Future<void> _completeOnboarding() async {
    await _preferences.setBool('onboarding_complete', true);
    if (!mounted) return;
    setState(() => _showOnboarding = false);
  }

  Future<void> _setTheme(ThemeMode mode) async {
    await _preferences.setString('theme_mode', mode.name);
    if (mounted) setState(() => _themeMode = mode);
  }

  Future<void> _setLeadDays(int days) async {
    await _preferences.setInt('notification_lead_days', days);
    if (mounted) setState(() => _notificationLeadDays = days);
  }

  void _goTo(AppSection section) => setState(() { _section = section; _selectedItemId = null; });

  void _saveItem(PantryItem item) {
    setState(() {
      final index = _items.indexWhere((oldItem) => oldItem.id == item.id);
      if (index == -1) {
        _items.add(item);
      } else {
        _items[index] = item;
      }
      _section = AppSection.home;
    });
    _showSnack('${item.name} added to your pantry');
  }

  void _updateStatus(PantryItem item, ItemStatus status) {
    setState(() => item.status = status);
    _showSnack(status == ItemStatus.used ? 'Marked as used' : 'Marked as wasted');
  }

  void _deleteItem(PantryItem item) {
    setState(() { _items.removeWhere((candidate) => candidate.id == item.id); _selectedItemId = null; _section = AppSection.home; });
    _showSnack('${item.name} deleted');
  }

  void _showSnack(String message) {
    if (!mounted) return;
    _messengerKey.currentState?..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return MaterialApp(debugShowCheckedModeBanner: false, theme: _buildTheme(Brightness.light), home: const Scaffold(body: Center(child: CircularProgressIndicator())));
    }
    return MaterialApp(debugShowCheckedModeBanner: false, scaffoldMessengerKey: _messengerKey, title: 'BestBefore', themeMode: _themeMode, theme: _buildTheme(Brightness.light), darkTheme: _buildTheme(Brightness.dark), home: _showOnboarding ? _buildOnboarding() : _buildShell());
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(seedColor: _green, brightness: brightness, surface: isDark ? const Color(0xFF111612) : _surface);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? const Color(0xFF111612) : _surface,
      fontFamily: 'Arial',
      appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1B251D) : Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: _green, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      cardTheme: CardThemeData(color: isDark ? const Color(0xFF1B251D) : Colors.white, elevation: 0, margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))),
    );
  }

  Widget _buildOnboarding() {
    final pages = [
      _OnboardingPageData(icon: Icons.inventory_2_outlined, eyebrow: 'A calmer kitchen starts here', title: 'Track what you have', body: 'Keep every fridge, freezer, and pantry item in one clear view so nothing gets forgotten.', accent: _green),
      _OnboardingPageData(icon: Icons.notifications_active_outlined, eyebrow: 'The right reminder at the right time', title: 'Get reminded before it is too late', body: 'Choose your reminder window and make the most of the food you already bought.', accent: const Color(0xFFFFA000)),
      _OnboardingPageData(icon: Icons.auto_graph_outlined, eyebrow: 'Small habits, meaningful impact', title: 'See how much you save', body: 'Turn less waste into a simple streak and see the value of using what you have.', accent: const Color(0xFF5C6BC0)),
    ];
    final page = pages[_onboardingPage];
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 20, 28, 24),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_BrandMark(compact: true), TextButton(onPressed: _completeOnboarding, child: Text(_onboardingPage == pages.length - 1 ? 'Ready' : 'Skip'))]),
                const SizedBox(height: 28),
                Center(
                  child: Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: page.accent.withValues(alpha: 0.12)),
                    child: Stack(alignment: Alignment.center, children: [
                      Container(width: 124, height: 124, decoration: BoxDecoration(borderRadius: BorderRadius.circular(38), gradient: const LinearGradient(colors: [_green, _lime], begin: Alignment.topLeft, end: Alignment.bottomRight), boxShadow: [BoxShadow(color: _green.withValues(alpha: 0.2), blurRadius: 22, offset: const Offset(0, 10))]), child: Icon(page.icon, size: 60, color: Colors.white)),
                      Positioned(right: 20, bottom: 26, child: Container(padding: const EdgeInsets.all(9), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.schedule, color: _green, size: 23))),
                    ]),
                  ),
                ),
                const SizedBox(height: 24),
                Text(page.eyebrow.toUpperCase(), style: TextStyle(color: page.accent, fontWeight: FontWeight.w800, letterSpacing: 1.3, fontSize: 12)),
                const SizedBox(height: 12),
                Text(page.title, style: const TextStyle(fontSize: 36, height: 1.05, fontWeight: FontWeight.w800, color: _ink)),
                const SizedBox(height: 16),
                Text(page.body, style: const TextStyle(fontSize: 16, height: 1.5, color: _muted)),
                const SizedBox(height: 28),
                Row(children: List.generate(pages.length, (index) => AnimatedContainer(duration: const Duration(milliseconds: 220), margin: const EdgeInsets.only(right: 7), width: index == _onboardingPage ? 28 : 8, height: 8, decoration: BoxDecoration(color: index == _onboardingPage ? page.accent : page.accent.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10))))),
                const SizedBox(height: 24),
                SizedBox(width: double.infinity, height: 56, child: FilledButton(onPressed: () { if (_onboardingPage == pages.length - 1) { _completeOnboarding(); } else { setState(() => _onboardingPage++); } }, child: Text(_onboardingPage == pages.length - 1 ? 'Get started' : 'Continue'))),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShell() {
    final selected = _selectedItemId == null ? null : _items.where((item) => item.id == _selectedItemId).firstOrNull;
    if (selected != null) {
      return ItemDetailScreen(item: selected, onBack: () => setState(() => _selectedItemId = null), onEdit: () => setState(() { _section = AppSection.add; _selectedItemId = null; }), onStatus: (status) => _updateStatus(selected, status), onDelete: () => _deleteItem(selected));
    }
    return AppShell(section: _section, items: _items, notificationLeadDays: _notificationLeadDays, themeMode: _themeMode, onSectionChanged: _goTo, onOpenItem: (item) => setState(() => _selectedItemId = item.id), onSaveItem: _saveItem, onSetLeadDays: _setLeadDays, onSetTheme: _setTheme, onClearData: () { setState(() => _items.clear()); _showSnack('All pantry items cleared'); }, onShowSnack: _showSnack);
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({required this.icon, required this.eyebrow, required this.title, required this.body, required this.accent});
  final IconData icon;
  final String eyebrow;
  final String title;
  final String body;
  final Color accent;
}

class AppShell extends StatefulWidget {
  const AppShell({required this.section, required this.items, required this.notificationLeadDays, required this.themeMode, required this.onSectionChanged, required this.onOpenItem, required this.onSaveItem, required this.onSetLeadDays, required this.onSetTheme, required this.onClearData, required this.onShowSnack, super.key});
  final AppSection section;
  final List<PantryItem> items;
  final int notificationLeadDays;
  final ThemeMode themeMode;
  final ValueChanged<AppSection> onSectionChanged;
  final ValueChanged<PantryItem> onOpenItem;
  final ValueChanged<PantryItem> onSaveItem;
  final ValueChanged<int> onSetLeadDays;
  final ValueChanged<ThemeMode> onSetTheme;
  final VoidCallback onClearData;
  final ValueChanged<String> onShowSnack;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  String _search = '';
  ItemCategory? _categoryFilter;
  ItemStatus? _statusFilter;

  List<PantryItem> get _filteredItems {
    final query = _search.trim().toLowerCase();
    return widget.items.where((item) {
      final matchesQuery = query.isEmpty || item.name.toLowerCase().contains(query);
      final matchesCategory = _categoryFilter == null || item.category == _categoryFilter;
      final matchesStatus = _statusFilter == null || item.status == _statusFilter;
      return matchesQuery && matchesCategory && matchesStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final content = switch (widget.section) {
      AppSection.home => _buildHome(),
      AppSection.add => AddItemScreen(onSaved: widget.onSaveItem),
      AppSection.stats => StatsScreen(items: widget.items),
      AppSection.settings => SettingsScreen(leadDays: widget.notificationLeadDays, themeMode: widget.themeMode, onSetLeadDays: widget.onSetLeadDays, onSetTheme: widget.onSetTheme, onClearData: widget.onClearData),
    };
    return Scaffold(body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1120), child: content))), bottomNavigationBar: _buildNavigationBar());
  }

  Widget _buildHome() {
    final activeItems = _filteredItems.where((item) => item.status == ItemStatus.active).toList()..sort((a, b) => a.daysLeft.compareTo(b.daysLeft));
    final urgent = activeItems.where((item) => item.daysLeft <= 3).length;
    final today = activeItems.where((item) => item.daysLeft <= 0).toList();
    final week = activeItems.where((item) => item.daysLeft > 0 && item.daysLeft <= 7).toList();
    final fresh = activeItems.where((item) => item.daysLeft > 7).toList();
    return SingleChildScrollView(padding: const EdgeInsets.fromLTRB(22, 20, 22, 28), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildTopBar(urgent),
      const SizedBox(height: 24),
      _buildSearchAndFilters(),
      const SizedBox(height: 28),
      if (_search.isNotEmpty || _categoryFilter != null || _statusFilter != null) Padding(padding: const EdgeInsets.only(bottom: 18), child: Text('${activeItems.length} active ${activeItems.length == 1 ? 'item' : 'items'} found', style: const TextStyle(color: _muted, fontWeight: FontWeight.w600))),
      _SectionList(title: 'Expiring today', subtitle: 'Use these first', items: today, emptyLabel: 'Nothing expires today', onOpenItem: widget.onOpenItem),
      const SizedBox(height: 24),
      _SectionList(title: 'This week', subtitle: 'Plan ahead', items: week, emptyLabel: 'Your week is looking good', onOpenItem: widget.onOpenItem),
      const SizedBox(height: 24),
      _SectionList(title: 'Fresh', subtitle: 'Plenty of time left', items: fresh, emptyLabel: 'Add an item to get started', onOpenItem: widget.onOpenItem),
    ]));
  }

  Widget _buildTopBar(int urgent) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_BrandMark(), SizedBox(height: 25), Text('Good morning, home cook.', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: _ink)), SizedBox(height: 6), Text('A little planning makes a big difference.', style: TextStyle(color: _muted, fontSize: 14))])),
    Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), decoration: BoxDecoration(color: _green.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(18)), child: Row(children: [const Icon(Icons.schedule, color: _green, size: 20), const SizedBox(width: 7), Text('$urgent expiring soon', style: const TextStyle(color: _green, fontWeight: FontWeight.w800, fontSize: 12))])),
  ]);

  Widget _buildSearchAndFilters() => Column(children: [
    TextField(onChanged: (value) => setState(() => _search = value), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search your pantry')),
    const SizedBox(height: 12),
    SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
      _FilterChip(label: 'All categories', selected: _categoryFilter == null, onTap: () => setState(() => _categoryFilter = null)),
      for (final category in ItemCategory.values) _FilterChip(label: categoryLabel(category), selected: _categoryFilter == category, onTap: () => setState(() => _categoryFilter = category)),
      _FilterChip(label: 'Used', selected: _statusFilter == ItemStatus.used, onTap: () => setState(() => _statusFilter = _statusFilter == ItemStatus.used ? null : ItemStatus.used)),
      _FilterChip(label: 'Wasted', selected: _statusFilter == ItemStatus.wasted, onTap: () => setState(() => _statusFilter = _statusFilter == ItemStatus.wasted ? null : ItemStatus.wasted)),
    ])),
  ]);

  Widget _buildNavigationBar() => NavigationBar(selectedIndex: widget.section.index, onDestinationSelected: (index) => widget.onSectionChanged(AppSection.values[index]), destinations: const [NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'), NavigationDestination(icon: Icon(Icons.add_circle_outline), selectedIcon: Icon(Icons.add_circle), label: 'Add'), NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Stats'), NavigationDestination(icon: Icon(Icons.tune_outlined), selectedIcon: Icon(Icons.tune), label: 'Settings')]);
}

class _SectionList extends StatelessWidget {
  const _SectionList({required this.title, required this.subtitle, required this.items, required this.emptyLabel, required this.onOpenItem});
  final String title;
  final String subtitle;
  final List<PantryItem> items;
  final String emptyLabel;
  final ValueChanged<PantryItem> onOpenItem;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))), Text(subtitle, style: const TextStyle(fontSize: 12, color: _muted, fontWeight: FontWeight.w600))]), const SizedBox(height: 12), if (items.isEmpty) Container(width: double.infinity, padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.58), borderRadius: BorderRadius.circular(18)), child: Row(children: [const Icon(Icons.check_circle_outline, color: _green), const SizedBox(width: 10), Text(emptyLabel, style: const TextStyle(color: _muted))])) else ...items.map((item) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _ItemCard(item: item, onTap: () => onOpenItem(item))))]);
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item, required this.onTap});
  final PantryItem item;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final urgency = urgencyColor(item.daysLeft);
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20), child: Ink(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Row(children: [
      Container(width: 52, height: 52, decoration: BoxDecoration(color: categoryColor(item.category).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(16)), child: Icon(categoryIcon(item.category), color: categoryColor(item.category))),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)), const SizedBox(height: 4), Text('${categoryLabel(item.category)} · Qty ${item.quantity}', style: const TextStyle(color: _muted, fontSize: 12))])),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: urgency.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)), child: Text(daysLabel(item.daysLeft), style: TextStyle(color: urgency, fontWeight: FontWeight.w800, fontSize: 12))), const SizedBox(height: 6), const Icon(Icons.chevron_right, color: _muted, size: 20)]),
    ])));
  }
}

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({required this.onSaved, this.existing, super.key});
  final ValueChanged<PantryItem> onSaved;
  final PantryItem? existing;
  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _priceController;
  late ItemCategory _category;
  late DateTime _expiryDate;
  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    _nameController = TextEditingController(text: item?.name ?? '');
    _quantityController = TextEditingController(text: '${item?.quantity ?? 1}');
    _priceController = TextEditingController(text: item == null || item.price == 0 ? '' : item.price.toStringAsFixed(2));
    _category = item?.category ?? ItemCategory.fridge;
    _expiryDate = item?.expiryDate ?? DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 3));
  }
  @override
  void dispose() { _nameController.dispose(); _quantityController.dispose(); _priceController.dispose(); super.dispose(); }
  Future<void> _chooseDate() async { final date = await showDatePicker(context: context, firstDate: DateTime.now().subtract(const Duration(days: 365)), lastDate: DateTime.now().add(const Duration(days: 3650)), initialDate: _expiryDate); if (date != null) setState(() => _expiryDate = date); }
  void _scanBarcode() { _nameController.text = 'Organic milk'; _category = ItemCategory.fridge; _expiryDate = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 5)); setState(() {}); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demo scan found Organic milk'))); }
  void _save() {
    final name = _nameController.text.trim();
    final quantity = int.tryParse(_quantityController.text.trim()) ?? 0;
    if (name.isEmpty || quantity < 1) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add a name and a quantity first'))); return; }
    final price = double.tryParse(_priceController.text.trim()) ?? 0;
    widget.onSaved(PantryItem(id: widget.existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(), name: name, category: _category, quantity: quantity, expiryDate: _expiryDate, price: price, status: widget.existing?.status ?? ItemStatus.active));
  }
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.fromLTRB(22, 24, 22, 28), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const _PageHeading(eyebrow: 'Pantry update', title: 'Add a new item', subtitle: 'Keep the details simple. You can edit them anytime.'),
    const SizedBox(height: 26),
    _UploadPlaceholder(onTap: _scanBarcode),
    const SizedBox(height: 24),
    TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Item name', hintText: 'e.g. Avocado, pasta, coffee')),
    const SizedBox(height: 14),
    const Text('Where does it live?', style: TextStyle(fontWeight: FontWeight.w800)),
    const SizedBox(height: 10),
    Wrap(spacing: 8, runSpacing: 8, children: ItemCategory.values.map((category) => ChoiceChip(label: Text(categoryLabel(category)), selected: _category == category, onSelected: (_) => setState(() => _category = category))).toList()),
    const SizedBox(height: 18),
    Row(children: [Expanded(child: TextField(controller: _quantityController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity', prefixIcon: Icon(Icons.numbers)))), const SizedBox(width: 12), Expanded(child: TextField(controller: _priceController, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Average price', prefixText: '\$ ')))]),
    const SizedBox(height: 18),
    InkWell(onTap: _chooseDate, borderRadius: BorderRadius.circular(16), child: InputDecorator(decoration: const InputDecoration(labelText: 'Expiry date', prefixIcon: Icon(Icons.event_outlined)), child: Text(formatDate(_expiryDate), style: const TextStyle(fontWeight: FontWeight.w700)))),
    const SizedBox(height: 22),
    OutlinedButton.icon(onPressed: _scanBarcode, icon: const Icon(Icons.qr_code_scanner), label: const Text('Scan barcode')),
    const SizedBox(height: 12),
    SizedBox(width: double.infinity, height: 54, child: FilledButton.icon(onPressed: _save, icon: const Icon(Icons.check), label: Text(widget.existing == null ? 'Save item' : 'Save changes'))),
  ]));
}

class _UploadPlaceholder extends StatelessWidget {
  const _UploadPlaceholder({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(22), child: Ink(height: 126, decoration: BoxDecoration(color: _green.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(22), border: Border.all(color: _green.withValues(alpha: 0.24))), child: const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_a_photo_outlined, color: _green, size: 30), SizedBox(height: 8), Text('Add a photo or tap to scan', style: TextStyle(color: _green, fontWeight: FontWeight.w800)), SizedBox(height: 3), Text('Optional', style: TextStyle(color: _muted, fontSize: 12))]))));
}

class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({required this.item, required this.onBack, required this.onEdit, required this.onStatus, required this.onDelete, super.key});
  final PantryItem item;
  final VoidCallback onBack;
  final VoidCallback onEdit;
  final ValueChanged<ItemStatus> onStatus;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) {
    final urgency = urgencyColor(item.daysLeft);
    return Scaffold(appBar: AppBar(leading: IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back)), title: const Text('Item details'), actions: [IconButton(onPressed: onEdit, icon: const Icon(Icons.edit_outlined))]), body: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(22, 10, 22, 32), child: Column(children: [
      Container(width: 150, height: 150, decoration: BoxDecoration(color: categoryColor(item.category).withValues(alpha: 0.14), borderRadius: BorderRadius.circular(44)), child: Icon(categoryIcon(item.category), size: 80, color: categoryColor(item.category))),
      const SizedBox(height: 24),
      Text(item.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: _ink)),
      const SizedBox(height: 8),
      Text('${categoryLabel(item.category)} · Quantity ${item.quantity}', style: const TextStyle(color: _muted)),
      const SizedBox(height: 26),
      Container(width: double.infinity, padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: urgency.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(22)), child: Column(children: [Text(daysLabel(item.daysLeft), style: TextStyle(color: urgency, fontSize: 28, fontWeight: FontWeight.w900)), const SizedBox(height: 5), Text('Expiry date: ${formatDate(item.expiryDate)}', style: const TextStyle(color: _muted))])),
      const SizedBox(height: 24),
      if (item.status != ItemStatus.active) Container(width: double.infinity, padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: _green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)), child: Text(item.status == ItemStatus.used ? 'This item was marked as used.' : 'This item was marked as wasted.', textAlign: TextAlign.center, style: const TextStyle(color: _green, fontWeight: FontWeight.w800))),
      const SizedBox(height: 12),
      Row(children: [Expanded(child: FilledButton.icon(onPressed: () => onStatus(ItemStatus.used), icon: const Icon(Icons.check_circle_outline), label: const Text('Mark used'))), const SizedBox(width: 10), Expanded(child: OutlinedButton.icon(onPressed: () => onStatus(ItemStatus.wasted), icon: const Icon(Icons.delete_sweep_outlined), label: const Text('Mark wasted')))]),
      const SizedBox(height: 12),
      TextButton.icon(onPressed: () => _confirmDelete(context), icon: const Icon(Icons.delete_outline, color: Colors.redAccent), label: const Text('Delete item', style: TextStyle(color: Colors.redAccent))),
    ])));
  }
  Future<void> _confirmDelete(BuildContext context) async { final delete = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: const Text('Delete this item?'), content: Text('Remove ${item.name} from your pantry?'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete'))])); if (delete == true) onDelete(); }
}

class StatsScreen extends StatelessWidget {
  const StatsScreen({required this.items, super.key});
  final List<PantryItem> items;
  @override
  Widget build(BuildContext context) {
    final used = items.where((item) => item.status == ItemStatus.used).length;
    final wasted = items.where((item) => item.status == ItemStatus.wasted).length;
    final saved = items.where((item) => item.status == ItemStatus.used).fold<double>(0, (sum, item) => sum + item.price);
    final totalResolved = used + wasted;
    final ratio = totalResolved == 0 ? 0.0 : used / totalResolved;
    return SingleChildScrollView(padding: const EdgeInsets.fromLTRB(22, 24, 22, 28), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _PageHeading(eyebrow: 'Your progress', title: 'Stats & insights', subtitle: 'A little visibility helps good habits stick.'),
      const SizedBox(height: 26),
      Row(children: [Expanded(child: _MetricCard(icon: Icons.savings_outlined, label: 'Estimated saved', value: '\$${saved.toStringAsFixed(2)}', color: _green)), const SizedBox(width: 12), Expanded(child: _MetricCard(icon: Icons.local_fire_department_outlined, label: 'No-waste streak', value: '${used == 0 ? 0 : used + 2} days', color: const Color(0xFFFF8A00)))]),
      const SizedBox(height: 18),
      Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('This week', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)), const SizedBox(height: 6), const Text('Used vs. wasted items', style: TextStyle(color: _muted)), const SizedBox(height: 22), SizedBox(height: 150, child: _BarChart(used: used, wasted: wasted)), const SizedBox(height: 14), Row(mainAxisAlignment: MainAxisAlignment.center, children: [const _LegendDot(color: _green, label: 'Used'), _LegendDot(color: Colors.orange, label: 'Wasted')])]))),
      const SizedBox(height: 18),
      Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Food saved from waste', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)), const SizedBox(height: 16), LinearProgressIndicator(value: ratio, minHeight: 10, borderRadius: BorderRadius.circular(12), color: _green, backgroundColor: _green.withValues(alpha: 0.12)), const SizedBox(height: 10), Text(totalResolved == 0 ? 'Mark an item as used to start your streak.' : '${(ratio * 100).round()}% of resolved items were used.', style: const TextStyle(color: _muted))]))),
      const SizedBox(height: 18),
      Container(width: double.infinity, padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: const LinearGradient(colors: [_green, Color(0xFF2E7D32)]), borderRadius: BorderRadius.circular(22)), child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.lightbulb_outline, color: _lime, size: 26), SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Kitchen tip', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)), SizedBox(height: 5), Text('Move items with the nearest expiry to eye level so they become the easiest choice.', style: TextStyle(color: Colors.white, height: 1.4))]))])),
    ]));
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.icon, required this.label, required this.value, required this.color});
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle), child: Icon(icon, color: color)), const SizedBox(height: 18), Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(label, style: const TextStyle(color: _muted, fontSize: 12))])));
}

class _BarChart extends StatelessWidget {
  const _BarChart({required this.used, required this.wasted});
  final int used;
  final int wasted;
  @override
  Widget build(BuildContext context) {
    final values = [used.toDouble(), wasted.toDouble(), (used * .65).clamp(0, 10).toDouble(), (wasted * .5).clamp(0, 10).toDouble(), (used * .8).clamp(0, 10).toDouble()];
    final maxValue = values.fold<double>(1, (max, value) => value > max ? value : max);
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    return Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceAround, children: List.generate(values.length, (index) => Column(mainAxisAlignment: MainAxisAlignment.end, children: [Expanded(child: Align(alignment: Alignment.bottomCenter, child: Container(width: 24, height: 106 * (values[index] / maxValue).clamp(0.08, 1), decoration: BoxDecoration(color: index.isOdd ? Colors.orange : _green, borderRadius: BorderRadius.circular(8))))), const SizedBox(height: 8), Text(days[index], style: const TextStyle(color: _muted, fontSize: 11))])));
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(children: [Container(width: 9, height: 9, decoration: BoxDecoration(color: color, shape: BoxShape.circle)), const SizedBox(width: 6), Text(label, style: const TextStyle(color: _muted, fontSize: 12))]);
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({required this.leadDays, required this.themeMode, required this.onSetLeadDays, required this.onSetTheme, required this.onClearData, super.key});
  final int leadDays;
  final ThemeMode themeMode;
  final ValueChanged<int> onSetLeadDays;
  final ValueChanged<ThemeMode> onSetTheme;
  final VoidCallback onClearData;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.fromLTRB(22, 24, 22, 28), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const _PageHeading(eyebrow: 'Make it yours', title: 'Settings', subtitle: 'Set up BestBefore to fit your routine.'),
    const SizedBox(height: 26),
    _SettingsSection(title: 'Reminders', children: [ListTile(contentPadding: EdgeInsets.zero, leading: const _SettingsIcon(icon: Icons.notifications_active_outlined, color: _green), title: const Text('Notification lead time', style: TextStyle(fontWeight: FontWeight.w800)), subtitle: Text('$leadDays days before expiry', style: const TextStyle(color: _muted)), trailing: DropdownButton<int>(value: leadDays, underline: const SizedBox.shrink(), items: const [DropdownMenuItem(value: 1, child: Text('1 day')), DropdownMenuItem(value: 3, child: Text('3 days')), DropdownMenuItem(value: 7, child: Text('7 days'))], onChanged: (value) { if (value != null) onSetLeadDays(value); }))]),
    const SizedBox(height: 16),
    _SettingsSection(title: 'Appearance', children: [ListTile(contentPadding: EdgeInsets.zero, leading: const _SettingsIcon(icon: Icons.brightness_6_outlined, color: Colors.indigo), title: const Text('Theme', style: TextStyle(fontWeight: FontWeight.w800)), subtitle: Text(themeLabel(themeMode), style: const TextStyle(color: _muted)), trailing: PopupMenuButton<ThemeMode>(initialValue: themeMode, onSelected: onSetTheme, itemBuilder: (context) => const [PopupMenuItem(value: ThemeMode.light, child: Text('Light')), PopupMenuItem(value: ThemeMode.dark, child: Text('Dark')), PopupMenuItem(value: ThemeMode.system, child: Text('System'))], child: const Icon(Icons.chevron_right)))]),
    const SizedBox(height: 16),
    _SettingsSection(title: 'Pantry', children: [ListTile(contentPadding: EdgeInsets.zero, leading: const _SettingsIcon(icon: Icons.category_outlined, color: Colors.orange), title: const Text('Manage categories', style: TextStyle(fontWeight: FontWeight.w800)), trailing: const Icon(Icons.chevron_right), onTap: () => showDialog(context: context, builder: (context) => AlertDialog(title: const Text('Categories'), content: const Text('Fridge, Freezer, and Pantry are ready to use. Custom categories are coming next.'), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done'))]))), ListTile(contentPadding: EdgeInsets.zero, leading: const _SettingsIcon(icon: Icons.delete_sweep_outlined, color: Colors.redAccent), title: const Text('Clear all data', style: TextStyle(fontWeight: FontWeight.w800)), subtitle: const Text('Remove every pantry item', style: TextStyle(color: _muted)), onTap: () => _confirmClear(context))]),
    const SizedBox(height: 16),
    _SettingsSection(title: 'About', children: [ListTile(contentPadding: EdgeInsets.zero, leading: const _SettingsIcon(icon: Icons.info_outline, color: _muted), title: const Text('About BestBefore', style: TextStyle(fontWeight: FontWeight.w800)), subtitle: const Text('Version 1.0.0 · Never waste food again.', style: TextStyle(color: _muted)), onTap: () => showAboutDialog(context: context, applicationName: 'BestBefore', applicationVersion: '1.0.0', applicationLegalese: 'Never waste food again.'))]),
  ]));
  Future<void> _confirmClear(BuildContext context) async { final clear = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: const Text('Clear all data?'), content: const Text('This removes every item from the current pantry.'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear data'))])); if (clear == true) onClearData(); }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.fromLTRB(18, 14, 18, 8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title.toUpperCase(), style: const TextStyle(fontSize: 11, letterSpacing: 1.2, color: _muted, fontWeight: FontWeight.w900)), const SizedBox(height: 4), ...children])));
}

class _SettingsIcon extends StatelessWidget {
  const _SettingsIcon({required this.icon, required this.color});
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle), child: Icon(icon, color: color, size: 20));
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({required this.eyebrow, required this.title, required this.subtitle});
  final String eyebrow;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(eyebrow.toUpperCase(), style: const TextStyle(color: _green, letterSpacing: 1.3, fontWeight: FontWeight.w900, fontSize: 12)), const SizedBox(height: 8), Text(title, style: const TextStyle(color: _ink, fontSize: 30, fontWeight: FontWeight.w900)), const SizedBox(height: 7), Text(subtitle, style: const TextStyle(color: _muted, fontSize: 14))]);
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [Container(width: compact ? 28 : 32, height: compact ? 28 : 32, decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), gradient: const LinearGradient(colors: [_green, _lime], begin: Alignment.topLeft, end: Alignment.bottomRight)), child: Icon(Icons.inventory_2_outlined, color: Colors.white, size: compact ? 17 : 20)), const SizedBox(width: 9), Text('BestBefore', style: TextStyle(fontSize: compact ? 18 : 20, fontWeight: FontWeight.w900, color: _ink))]);
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(right: 8), child: FilterChip(label: Text(label), selected: selected, onSelected: (_) => onTap(), showCheckmark: false, selectedColor: _green.withValues(alpha: 0.16), backgroundColor: Colors.white, side: BorderSide.none, labelStyle: TextStyle(color: selected ? _green : _muted, fontWeight: FontWeight.w700, fontSize: 12)));
}

String categoryLabel(ItemCategory category) => switch (category) { ItemCategory.fridge => 'Fridge', ItemCategory.freezer => 'Freezer', ItemCategory.pantry => 'Pantry' };
IconData categoryIcon(ItemCategory category) => switch (category) { ItemCategory.fridge => Icons.kitchen_outlined, ItemCategory.freezer => Icons.ac_unit, ItemCategory.pantry => Icons.inventory_2_outlined };
Color categoryColor(ItemCategory category) => switch (category) { ItemCategory.fridge => const Color(0xFF00897B), ItemCategory.freezer => const Color(0xFF5C6BC0), ItemCategory.pantry => const Color(0xFFFF8A00) };
Color urgencyColor(int days) => days <= 0 ? const Color(0xFFE53935) : days <= 3 ? const Color(0xFFFF8A00) : _green;
String daysLabel(int days) => days < 0 ? '${days.abs()} days late' : days == 0 ? 'Expires today' : days == 1 ? '1 day left' : '$days days left';
String formatDate(DateTime date) => '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
String themeLabel(ThemeMode mode) => switch (mode) { ThemeMode.light => 'Light', ThemeMode.dark => 'Dark', ThemeMode.system => 'System default' };
