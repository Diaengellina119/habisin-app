import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/calc.dart';
import '../../core/constants.dart';
import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/validators.dart';
import '../../data/models/category.dart';
import '../../data/models/ingredient.dart';
import '../../data/models/ingredient_unit.dart';
import '../../data/models/pantry_item.dart';
import '../../shared/widgets/app_banner.dart';
import '../../shared/widgets/app_dialog.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/category_avatar.dart';

/// S2 Tambah Bahan dan mode ubah (PRD 9.1 & 10.6).
class ItemFormPage extends ConsumerStatefulWidget {
  const ItemFormPage({super.key, this.id});

  final int? id;

  bool get isEdit => id != null;

  @override
  ConsumerState<ItemFormPage> createState() => _ItemFormPageState();
}

class _ItemFormPageState extends ConsumerState<ItemFormPage> {
  final _name = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _price = TextEditingController();
  final _nameFocus = FocusNode();

  Category? _category;
  Ingredient? _ingredient;
  String _storage = 'fridge';
  DateTime _boughtAt = dateOnly(DateTime.now());
  DateTime? _expiresAt;
  String _unit = 'kg';
  List<String> _units = const ['kg', 'gram', 'ons'];
  double? _quantityKg;
  double? _co2eKg;
  bool _expiryTouched = false;
  bool _priceTouched = false;
  bool _manualIngredient = false;
  bool _showSuggestions = false;
  bool _loadingEdit = false;
  bool _saving = false;
  int _recalcToken = 0;

  String? _categoryError;
  String? _nameError;
  String? _expiryError;
  String? _quantityError;
  String? _priceError;
  String? _formError;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit) {
      _loadingEdit = true;
      _loadEdit();
    } else {
      _nameFocus.addListener(_onNameFocus);
    }
  }

  @override
  void dispose() {
    _nameFocus.removeListener(_onNameFocus);
    _nameFocus.dispose();
    _name.dispose();
    _quantity.dispose();
    _price.dispose();
    super.dispose();
  }

  void _onNameFocus() {
    if (_nameFocus.hasFocus && !widget.isEdit && _category != null) {
      setState(() => _showSuggestions = true);
    }
  }

  static const _fixedUnits = <String>['kg', 'gram', 'ons'];

  List<String> _unitsFrom(List<IngredientUnit> rows) {
    final extra = rows
        .map((row) => row.unit)
        .where((unit) => !_fixedUnits.contains(unit))
        .toList();
    return [..._fixedUnits, ...extra];
  }

  String _defaultUnit(List<String> units) =>
      units.contains('pcs') ? 'pcs' : 'kg';

  Ingredient? _exactMatch(List<Ingredient> source) {
    final needle = _name.text.trim().toLowerCase();
    if (needle.isEmpty) return null;
    for (final ingredient in source) {
      if (ingredient.name.trim().toLowerCase() == needle) return ingredient;
    }
    return null;
  }

  /// Umur simpan efektif: dari katalog bahan terpilih, atau dari konstanta
  /// manual bila belum ada bahan katalog yang dipilih (PRD 9.1).
  int? get _effectiveShelfDays {
    final ingredient = _ingredient;
    if (ingredient != null) return shelfLifeDays(ingredient, _storage);
    return AppConstants.kManualShelfLifeDays[_storage];
  }

  DateTime? get _estimatedExpiry =>
      computeExpiry(_boughtAt, _effectiveShelfDays);

  Future<void> _loadEdit() async {
    try {
      final session = await ref.read(sessionControllerProvider.future);
      final userId = session.userId;
      final id = widget.id;
      if (userId == null || id == null) return;
      final item = await ref.read(pantryRepositoryProvider).byId(userId, id);
      if (item == null || !mounted) return;
      final catalog = ref.read(catalogRepositoryProvider);
      final category = await catalog.category(item.categoryId);
      final ingredient = item.ingredientId == null
          ? null
          : await catalog.ingredient(item.ingredientId!);
      final units = ingredient == null
          ? _fixedUnits
          : _unitsFrom(await catalog.units(ingredient.id));
      final unit = units.contains(item.unit) ? item.unit : _defaultUnit(units);
      if (!mounted) return;

      _name.text = item.name;
      _quantity.text = AppFormat.decimal(item.quantity);
      _price.text = item.priceIdr == null ? '' : AppFormat.number(item.priceIdr!);
      _category = category;
      _ingredient = ingredient;
      _storage = item.storage;
      _boughtAt = dateOnly(item.boughtAt);
      _expiresAt = dateOnly(item.expiresAt);
      _units = List.unmodifiable(units);
      _unit = unit;
      _quantityKg = item.quantityKg;
      _co2eKg = item.co2eKg;
      // Tanggal tersimpan tidak membawa penanda "diubah manual". Anggap sebagai
      // estimasi agar mengganti penyimpanan/tanggal beli tetap menghitung ulang.
      _expiryTouched = false;
      _priceTouched = true;
      _manualIngredient = ingredient == null;
      setState(() => _loadingEdit = false);
      await _recalculate();
    } catch (_) {
      if (mounted) setState(() => _loadingEdit = false);
    }
  }

  List<Ingredient> _suggestions(List<Ingredient> source) {
    final needle = _name.text.trim().toLowerCase();
    if (needle.isEmpty) return source.take(8).toList(growable: false);
    return source
        .where((item) => item.name.toLowerCase().contains(needle))
        .take(8)
        .toList(growable: false);
  }

  Future<void> _recalculate({bool allowPriceSuggestion = false}) async {
    final token = ++_recalcToken;
    final quantity = AppFormat.parseDecimal(_quantity.text);
    final ingredient = _ingredient;
    double? kgPerUnit;
    if (ingredient != null && !_fixedUnits.contains(_unit)) {
      kgPerUnit = await ref
          .read(catalogRepositoryProvider)
          .kgPerUnit(ingredient.id, _unit);
    }
    if (!mounted || token != _recalcToken) return;

    final weight = quantity == null || quantity <= 0
        ? null
        : toKg(quantity, _unit, kgPerUnit: kgPerUnit);
    final co2 = co2eKg(weight, ingredient?.emissionFactorKgco2ePerKg);

    if (!_priceTouched &&
        (allowPriceSuggestion || _price.text.isEmpty) &&
        ingredient?.avgPricePerKgIdr != null &&
        weight != null) {
      final suggested = (ingredient!.avgPricePerKgIdr! * weight).round();
      _price.text = AppFormat.number(suggested);
    }

    setState(() {
      _quantityKg = weight;
      _co2eKg = co2;
      _quantityError = null;
    });
  }

  void _selectCategory(Category category) {
    setState(() {
      _category = category;
      _categoryError = null;
      if (!widget.isEdit) {
        _ingredient = null;
        _manualIngredient = false;
        _name.clear();
        _showSuggestions = true;
        _expiresAt = _estimatedExpiry;
        _expiryTouched = false;
        _units = _fixedUnits;
        _unit = 'kg';
        _quantityKg = null;
        _co2eKg = null;
      }
    });
  }

  Future<void> _selectIngredient(Ingredient ingredient) async {
    final units = _unitsFrom(
      await ref.read(catalogRepositoryProvider).units(ingredient.id),
    );
    if (!mounted) return;
    setState(() {
      _ingredient = ingredient;
      _manualIngredient = false;
      _name.text = ingredient.name;
      _nameError = null;
      _storage = ingredient.defaultStorage;
      _expiryTouched = false;
      _expiresAt = computeExpiry(_boughtAt, shelfLifeDays(ingredient, _storage));
      _units = List.unmodifiable(units);
      _unit = _defaultUnit(units);
      _showSuggestions = false;
      _nameFocus.unfocus();
    });
    await _recalculate(allowPriceSuggestion: true);
  }

  void _selectManual() {
    setState(() {
      _ingredient = null;
      _manualIngredient = true;
      _showSuggestions = false;
      _expiresAt = computeExpiry(
        _boughtAt,
        AppConstants.kManualShelfLifeDays[_storage],
      );
      _expiryTouched = false;
      _units = _fixedUnits;
      _unit = 'kg';
    });
    _nameFocus.unfocus();
    _recalculate();
  }

  void _changeStorage(String storage) {
    setState(() {
      _storage = storage;
      _expiresAt = recomputeExpiryIfAuto(
        currentExpiresAt: _expiresAt,
        expiryManuallyChanged: _expiryTouched,
        boughtAt: _boughtAt,
        shelfDays: _effectiveShelfDays,
      );
    });
  }

  Future<void> _pickBoughtAt() async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _boughtAt.isAfter(today) ? today : _boughtAt,
      firstDate: DateTime(2000),
      lastDate: today,
      helpText: 'Pilih tanggal beli',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _boughtAt = dateOnly(picked);
      _expiresAt = recomputeExpiryIfAuto(
        currentExpiresAt: _expiresAt,
        expiryManuallyChanged: _expiryTouched,
        boughtAt: _boughtAt,
        shelfDays: _effectiveShelfDays,
      );
    });
  }

  Future<void> _pickExpiry() async {
    final initial = _expiresAt ?? _boughtAt.add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(_boughtAt) ? _boughtAt : initial,
      firstDate: _boughtAt,
      lastDate: DateTime(_boughtAt.year + 10),
      helpText: 'Pilih tanggal kedaluwarsa',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _expiresAt = dateOnly(picked);
      _expiryTouched = true;
      _expiryError = null;
    });
  }

  void _incrementQuantity() {
    final value = AppFormat.parseDecimal(_quantity.text) ?? 0;
    final next = (value + 1).clamp(0.001, 9999.999);
    _quantity.text = AppFormat.decimal(next);
    _recalculate();
  }

  void _decrementQuantity() {
    final value = AppFormat.parseDecimal(_quantity.text) ?? 1;
    final next = (value - 1).clamp(0.001, 9999.999);
    _quantity.text = AppFormat.decimal(next);
    _recalculate();
  }

  void _onPriceChanged(String raw) {
    final digits = AppValidators.onlyDigits(raw);
    final formatted =
        digits.isEmpty ? '' : AppFormat.number(int.parse(digits));
    if (formatted != raw) {
      _price.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    _priceTouched = true;
    if (_priceError != null) setState(() => _priceError = null);
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final quantity = AppFormat.parseDecimal(_quantity.text);
    final priceDigits = AppValidators.onlyDigits(_price.text);
    final price = priceDigits.isEmpty ? null : int.tryParse(priceDigits);

    setState(() {
      _formError = null;
      _categoryError = _category == null ? 'Pilih kategori.' : null;
      _nameError = name.isEmpty ? 'Nama bahan wajib diisi.' : null;
      _expiryError = expiryValidationMessage(_expiresAt, _boughtAt);
      _quantityError = quantity == null || quantity <= 0
          ? 'Jumlah harus lebih dari 0.'
          : quantity > 9999.999
              ? 'Jumlah maksimal 9.999,999.'
              : null;
      _priceError = priceDigits.isNotEmpty && price == null
          ? 'Harga harus bilangan bulat.'
          : null;
    });

    final invalid = _categoryError != null ||
        _nameError != null ||
        _expiryError != null ||
        _quantityError != null ||
        _priceError != null;
    if (invalid) return;
    if (_category == null || _expiresAt == null || quantity == null) return;

    setState(() => _saving = true);
    try {
      final session = await ref.read(sessionControllerProvider.future);
      final userId = session.userId;
      if (userId == null) {
        setState(() => _formError = 'Sesi tidak ditemukan. Masuk ulang.');
        return;
      }

      final weight = _quantityKg;
      final co2 = _co2eKg;

      if (widget.isEdit) {
        final existing =
            await ref.read(pantryRepositoryProvider).byId(userId, widget.id!);
        if (existing == null) {
          setState(() => _formError = 'Bahan tidak ditemukan.');
          return;
        }
        await ref.read(pantryRepositoryProvider).update(
              existing.copyWith(
                storage: _storage,
                quantity: quantity,
                unit: _unit,
                quantityKg: weight,
                priceIdr: price,
                co2eKg: co2,
                boughtAt: _boughtAt,
                expiresAt: _expiresAt,
              ),
              now: DateTime.now(),
            );
      } else {
        await ref.read(pantryRepositoryProvider).add(
              PantryItem(
                userId: userId,
                ingredientId: _ingredient?.id,
                name: name,
                categoryId: _category!.id,
                storage: _storage,
                quantity: quantity,
                unit: _unit,
                quantityKg: weight,
                priceIdr: price,
                co2eKg: co2,
                boughtAt: _boughtAt,
                expiresAt: _expiresAt!,
              ),
              now: DateTime.now(),
            );
      }

      ref.read(dataVersionProvider.notifier).bump();

      if (!widget.isEdit) {
        await _explainNotificationsOnce();
      }
      if (!mounted) return;

      final expiryText = AppFormat.date(_expiresAt!);
      showAppSnackBar(
        context,
        '$name aman sampai $expiryText. Kami ingatkan H-2.',
      );
      context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _formError = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _explainNotificationsOnce() async {
    final db = ref.read(databaseProvider);
    if (await db.getMeta(AppConstants.metaNotifExplained) == '1') return;
    await db.setMeta(AppConstants.metaNotifExplained, '1');
    if (!mounted) return;
    final enable = await showAppDialog(
      context,
      title: 'Aktifkan notifikasi',
      message:
          'Aktifkan notifikasi agar kami bisa mengingatkan sebelum bahan kedaluwarsa.',
      confirmLabel: 'Aktifkan',
      cancelLabel: 'Nanti',
      icon: Icons.notifications_active_outlined,
    );
    if (!enable) return;
    await ref.read(notificationServiceProvider).requestPermission();
    ref.invalidate(notificationPermissionProvider);
    final userId = (await ref.read(sessionControllerProvider.future)).userId;
    if (userId != null) {
      final active = await ref.read(pantryRepositoryProvider).active(userId);
      await ref.read(notificationServiceProvider).rescheduleAll(active);
    }
  }

  Future<void> _delete() async {
    final id = widget.id;
    if (id == null) return;
    final confirmed = await showAppDialog(
      context,
      title: 'Hapus ${_name.text.trim()}?',
      message: 'Tindakan ini tidak bisa dibatalkan.',
      confirmLabel: 'Hapus',
      destructive: true,
      icon: Icons.delete_outline,
    );
    if (!confirmed || !mounted) return;
    setState(() => _saving = true);
    try {
      final session = await ref.read(sessionControllerProvider.future);
      final userId = session.userId;
      if (userId == null) return;
      final item =
          await ref.read(pantryRepositoryProvider).byId(userId, id);
      if (item == null) return;
      await ref.read(pantryRepositoryProvider).delete(item);
      ref.read(dataVersionProvider.notifier).bump();
      if (!mounted) return;
      showAppSnackBar(context, 'Catatan ${item.name} dihapus.');
      context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _formError = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final ingredientsAsync = ref.watch(ingredientsProvider(_category?.id));
    final suggestions = _suggestions(ingredientsAsync.value ?? const []);

    return AppPage(
      title: widget.isEdit ? 'Ubah Bahan Makanan' : 'Tambah Bahan Makanan',
      body: _loadingEdit
          ? const AppLoading(message: 'Memuat bahan...')
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.lg,
                AppSpacing.screen,
                AppSpacing.xxxl,
              ),
              children: [
                if (_formError != null) ...[
                  AppBanner(
                    message: _formError!,
                    icon: Icons.error_outline,
                    danger: true,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                _FieldLabel('Kategori'),
                const SizedBox(height: AppSpacing.sm),
                _PickerField(
                  text: _category?.name,
                  hint: 'Pilih kategori',
                  leading: _category == null
                      ? null
                      : CategoryAvatar(
                          categoryId: _category!.id,
                          categories: categories,
                          size: AppSizes.iconLarge,
                        ),
                  enabled: !widget.isEdit,
                  errorText: _categoryError,
                  onTap: _showCategorySheet,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Nama Bahan',
                  controller: _name,
                  hint: _category == null
                      ? 'Pilih kategori terlebih dahulu'
                      : 'Cari atau ketik nama bahan',
                  focusNode: _nameFocus,
                  enabled: _category != null && !widget.isEdit,
                  readOnly: widget.isEdit,
                  suffix: widget.isEdit
                      ? const Icon(Icons.lock_outline,
                          size: AppSizes.iconMedium,
                          color: AppColors.textSecondary)
                      : null,
                  errorText: _nameError,
                  onChanged: (value) {
                    if (!widget.isEdit && _category != null) {
                      final exact = _exactMatch(suggestions);
                      if (exact != null) {
                        _selectIngredient(exact);
                        return;
                      }
                    }
                    if (_nameError != null) {
                      setState(() => _nameError = null);
                    }
                    if (_ingredient != null &&
                        value.trim() != _ingredient!.name) {
                      setState(() {
                        _ingredient = null;
                        _manualIngredient = true;
                        _units = _fixedUnits;
                        _unit = 'kg';
                        _quantityKg = null;
                        _co2eKg = null;
                        _expiresAt = recomputeExpiryIfAuto(
                          currentExpiresAt: _expiresAt,
                          expiryManuallyChanged: _expiryTouched,
                          boughtAt: _boughtAt,
                          shelfDays: AppConstants.kManualShelfLifeDays[_storage],
                        );
                      });
                    }
                    if (!_showSuggestions) {
                      setState(() => _showSuggestions = true);
                    } else {
                      setState(() {});
                    }
                  },
                ),
                if (!widget.isEdit &&
                    _category != null &&
                    _showSuggestions &&
                    suggestions.isNotEmpty)
                  _SuggestionList(
                    suggestions: suggestions,
                    onSelected: _selectIngredient,
                  ),
                if (!widget.isEdit &&
                    _category != null &&
                    _showSuggestions && (_name.text.trim().isNotEmpty || _manualIngredient))
                  _ManualOption(
                    selected: _manualIngredient,
                    onTap: _selectManual,
                  ),
                if (_manualIngredient)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      'Bahan manual: emisi karbon tidak terhitung.',
                      style: AppTextStyles.label1Secondary,
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),
                _FieldLabel('Jenis Penyimpanan'),
                const SizedBox(height: AppSpacing.sm),
                _StoragePicker(
                  value: _storage,
                  onChanged: _changeStorage,
                ),
                const SizedBox(height: AppSpacing.lg),
                _DateField(
                  label: 'Tanggal Beli',
                  value: AppFormat.date(_boughtAt),
                  onTap: _pickBoughtAt,
                ),
                const SizedBox(height: AppSpacing.lg),
                _DateField(
                  label: 'Perkiraan Tanggal Kedaluwarsa',
                  value: _expiresAt == null ? '-' : AppFormat.date(_expiresAt!),
                  caption: 'Perkiraan',
                  placeholder: _expiresAt == null,
                  errorText: _expiryError,
                  onTap: _pickExpiry,
                ),
                const SizedBox(height: AppSpacing.lg),
                _FieldLabel('Jumlah dan Satuan'),
                const SizedBox(height: AppSpacing.sm),
                _QuantityRow(
                  controller: _quantity,
                  unit: _unit,
                  onChanged: (_) => _recalculate(),
                  onIncrement: _incrementQuantity,
                  onDecrement: _decrementQuantity,
                ),
                if (_quantityError != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _quantityError!,
                    style: AppTextStyles.label1Medium
                        .copyWith(color: AppColors.danger700),
                  ),
                ],
                if (_quantityKg != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      '≈ ${AppFormat.decimal(_quantityKg!)} kg (perkiraan)',
                      style: AppTextStyles.label1Secondary,
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                _UnitPicker(
                  units: _units,
                  value: _unit,
                  onChanged: (unit) {
                    setState(() => _unit = unit);
                    _recalculate(allowPriceSuggestion: true);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Harga Beli',
                  controller: _price,
                  hint: 'Opsional',
                  prefixText: 'Rp ',
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  errorText: _priceError,
                  onChanged: _onPriceChanged,
                ),
                const SizedBox(height: AppSpacing.lg),
                _FieldLabel('Estimasi Emisi Karbon'),
                const SizedBox(height: AppSpacing.sm),
                _ReadOnlyBox(
                  value: _co2eKg == null
                      ? '-'
                      : '≈ ${AppFormat.carbon(_co2eKg)}',
                  caption: 'Perkiraan dari berat dan faktor emisi katalog.',
                ),
                if (widget.isEdit) ...[
                  const SizedBox(height: AppSpacing.xxl),
                  Center(
                    child: TextButton(
                      onPressed: _saving ? null : _delete,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.danger700,
                      ),
                      child: const Text('Hapus catatan'),
                    ),
                  ),
                ],
              ],
            ),
      bottom: FilledButton(
        onPressed: _saving ? null : _save,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
        ),
        child: _saving
            ? const SizedBox(
                width: AppSizes.iconMedium,
                height: AppSizes.iconMedium,
                child: CircularProgressIndicator(
                  strokeWidth: AppSizes.progressStrokeSmall,
                  color: AppColors.surface100,
                ),
              )
            : const Text('Simpan'),
      ),
    );
  }

  Future<void> _showCategorySheet() async {
    if (widget.isEdit) return;
    final categories = ref.read(categoriesProvider).value ?? const <Category>[];
    if (categories.isEmpty) return;
    final selected = await showModalBottomSheet<Category>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'Pilih Kategori',
                style: AppTextStyles.subheading2SemiBold,
              ),
            ),
            for (final category in categories)
              ListTile(
                leading: CategoryAvatar(
                  categoryId: category.id,
                  categories: categories,
                ),
                title: Text(category.name),
                onTap: () => Navigator.of(context).pop(category),
              ),
          ],
        ),
      ),
    );
    if (selected != null && mounted) _selectCategory(selected);
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTextStyles.paragraph2Medium);
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.text,
    required this.hint,
    required this.onTap,
    this.leading,
    this.errorText,
    this.enabled = true,
  });

  final String? text;
  final String hint;
  final VoidCallback onTap;
  final Widget? leading;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: AppColors.background300,
          borderRadius: AppRadius.fieldBorder,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onTap : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: AppSizes.field),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    child: Text(
                      text ?? hint,
                      style: text == null
                          ? AppTextStyles.paragraph1Regular
                              .copyWith(color: AppColors.textSecondary)
                          : AppTextStyles.paragraph1Regular,
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    size: AppSizes.iconMedium,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            errorText!,
            style:
                AppTextStyles.label1Medium.copyWith(color: AppColors.danger700),
          ),
        ],
      ],
    );
  }
}

class _SuggestionList extends StatelessWidget {
  const _SuggestionList({required this.suggestions, required this.onSelected});

  final List<Ingredient> suggestions;
  final ValueChanged<Ingredient> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.xs),
      constraints:
          const BoxConstraints(maxHeight: AppSizes.maxDropdownHeight),
      decoration: BoxDecoration(
        color: AppColors.surface100,
        borderRadius: AppRadius.fieldBorder,
        border: Border.all(color: AppColors.background600),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: suggestions.length,
        separatorBuilder: (context, index) =>
            const Divider(height: 1, color: AppColors.background400),
        itemBuilder: (context, index) {
          final ingredient = suggestions[index];
          return ListTile(
            dense: true,
            title: Text(ingredient.name),
            subtitle: Text(
              AppConstants.storageLabels[ingredient.defaultStorage] ??
                  ingredient.defaultStorage,
              style: AppTextStyles.label1Secondary,
            ),
            onTap: () => onSelected(ingredient),
          );
        },
      ),
    );
  }
}

class _ManualOption extends StatelessWidget {
  const _ManualOption({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary100 : AppColors.surface100,
      borderRadius: AppRadius.fieldBorder,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: AppSizes.touch,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              const Icon(Icons.edit_outlined, size: AppSizes.iconMedium),
              const SizedBox(width: AppSpacing.sm),
              Text('Lainnya (bahan manual)',
                  style: AppTextStyles.paragraph2Medium),
              const Spacer(),
              if (selected)
                const Icon(
                  Icons.check_circle,
                  size: AppSizes.iconMedium,
                  color: AppColors.primary500,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoragePicker extends StatelessWidget {
  const _StoragePicker({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final storage in AppConstants.storages)
          _PillOption(
            label: storage.label,
            selected: storage.value == value,
            onTap: () => onChanged(storage.value),
          ),
      ],
    );
  }
}

class _UnitPicker extends StatelessWidget {
  const _UnitPicker({
    required this.units,
    required this.value,
    required this.onChanged,
  });

  final List<String> units;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final unit in units)
          _PillOption(
            label: AppConstants.unitLabels[unit] ?? unit,
            selected: unit == value,
            onTap: () => onChanged(unit),
          ),
      ],
    );
  }
}

class _PillOption extends StatelessWidget {
  const _PillOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground =
        selected ? AppColors.surface100 : AppColors.text500;
    return Semantics(
      button: true,
      selected: selected,
      child: SizedBox(
        height: AppSizes.touch,
        child: Material(
          color: selected ? AppColors.primary500 : AppColors.background300,
          borderRadius: BorderRadius.circular(AppRadius.full),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    const Icon(Icons.check,
                        size: AppSizes.nutrition, color: AppColors.surface100),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  Text(
                    label,
                    style: AppTextStyles.label1SemiBold
                        .copyWith(color: foreground),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
    this.caption,
    this.placeholder = false,
    this.errorText,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final String? caption;
  final bool placeholder;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.paragraph2Medium),
        const SizedBox(height: AppSpacing.sm),
        Material(
          color: AppColors.background300,
          borderRadius: AppRadius.fieldBorder,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: AppSizes.field),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: placeholder
                          ? AppTextStyles.paragraph1Regular
                              .copyWith(color: AppColors.textSecondary)
                          : AppTextStyles.paragraph1Regular,
                    ),
                  ),
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: AppSizes.iconMedium,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (caption != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(caption!, style: AppTextStyles.label1Secondary),
        ],
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            errorText!,
            style:
                AppTextStyles.label1Medium.copyWith(color: AppColors.danger700),
          ),
        ],
      ],
    );
  }
}

class _QuantityRow extends StatelessWidget {
  const _QuantityRow({
    required this.controller,
    required this.unit,
    required this.onChanged,
    required this.onIncrement,
    required this.onDecrement,
  });

  final TextEditingController controller;
  final String unit;
  final ValueChanged<String> onChanged;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Material(
          color: AppColors.background300,
          borderRadius: AppRadius.fieldBorder,
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              IconButton(
                onPressed: onDecrement,
                tooltip: 'Kurangi jumlah',
                icon: const Icon(Icons.remove),
              ),
              SizedBox(
                width: AppSizes.avatarLarge,
                child: TextField(
                  controller: controller,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textAlign: TextAlign.center,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                  ),
                  style: AppTextStyles.paragraph1SemiBold,
                  onChanged: onChanged,
                ),
              ),
              IconButton(
                onPressed: onIncrement,
                tooltip: 'Tambah jumlah',
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            AppConstants.unitLabels[unit] ?? unit,
            style: AppTextStyles.paragraph1Medium,
          ),
        ),
      ],
    );
  }
}

class _ReadOnlyBox extends StatelessWidget {
  const _ReadOnlyBox({required this.value, required this.caption});

  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.background300,
        borderRadius: AppRadius.fieldBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppTextStyles.paragraph1SemiBold),
          const SizedBox(height: AppSpacing.xs),
          Text(caption, style: AppTextStyles.label1Secondary),
        ],
      ),
    );
  }
}
