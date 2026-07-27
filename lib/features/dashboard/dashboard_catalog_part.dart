part of 'dashboard_screen.dart';

class _CatalogScreen extends StatelessWidget {
  const _CatalogScreen();

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    if (!_canUseFeature(context, AppFeature.catalog)) {
      return const _PlusLockedScaffold(feature: AppFeature.catalog);
    }

    return Scaffold(
      backgroundColor: CdbColors.pageOf(context),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: CdbColors.brand.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                color: CdbColors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text.catalog,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: CdbColors.appBackgroundGradientOf(context),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.all(_cdbPagePadding(context)),
            child: Container(
              padding: EdgeInsets.all(_cdbPanelPadding(context)),
              decoration: BoxDecoration(
                gradient: CdbColors.panelGradientOf(context),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: CdbColors.lineOf(context)),
                boxShadow: [
                  BoxShadow(
                    color: CdbColors.black.withValues(alpha: 0.08),
                    blurRadius: 22,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: const _CatalogTab(),
            ),
          ),
        ),
      ),
    );
  }
}

class _CatalogTab extends StatelessWidget {
  const _CatalogTab();

  Future<void> _exportPdf(BuildContext context) async {
    final text = AppText.read(context);
    final store = context.read<AppStore>();
    final items = store.catalogItemsSorted(activeOnly: true);

    if (items.isEmpty) {
      _showCdbNotice(context, text.catalogNoActiveItems);
      return;
    }

    _showCdbNotice(context, text.generatingPdf);

    try {
      await const CatalogPdfService().openCatalogPdf(
        items: items,
        english: store.profile.isEnglish,
      );
    } catch (_) {
      if (!context.mounted) return;
      _showCdbNotice(context, text.catalogPdfError);
    }
  }

  Future<void> _sharePdf(BuildContext context) async {
    final text = AppText.read(context);
    final store = context.read<AppStore>();
    final items = store.catalogItemsSorted(activeOnly: true);

    if (items.isEmpty) {
      _showCdbNotice(context, text.catalogNoActiveItems);
      return;
    }

    _showCdbNotice(context, text.generatingPdf);

    try {
      await const CatalogPdfService().shareCatalogPdf(
        items: items,
        english: store.profile.isEnglish,
      );
    } catch (_) {
      if (!context.mounted) return;
      _showCdbNotice(context, text.catalogPdfError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final text = AppText.of(context);
    final items = store.catalogItemsSorted();

    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: CdbColors.panelOf(context),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: CdbColors.brand.withValues(alpha: 0.14)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.045),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: CdbColors.brand.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      color: CdbColors.brand,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          text.catalog,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: CdbColors.textStrongOf(context),
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          text.catalogHint,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: CdbColors.textMutedOf(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _cdbResponsiveActions(
                children: [
                  _ActionBtn(
                    color: CdbColors.brand,
                    icon: Icons.add,
                    label: text.addCatalogItem,
                    onTap: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const _CatalogItemSheet(),
                    ),
                  ),
                  _ActionBtn(
                    color: CdbColors.income,
                    icon: Icons.picture_as_pdf_outlined,
                    label: text.exportCatalogPdf,
                    onTap: () => _exportPdf(context),
                  ),
                  _ActionBtn(
                    color: CdbColors.savings,
                    icon: Icons.ios_share_outlined,
                    label: text.sendCatalogPdf,
                    onTap: () => _sharePdf(context),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _cdbResponsiveActions(
          children: [
            ResumenCard(
              titulo: text.catalogProducts,
              monto: store.catalogProductCount.toString(),
              color: CdbColors.brand,
              icon: Icons.shopping_bag_outlined,
            ),
            ResumenCard(
              titulo: text.catalogServices,
              monto: store.catalogServiceCount.toString(),
              color: CdbColors.income,
              icon: Icons.design_services_outlined,
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          _CatalogEmptyState(text: text)
        else
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CatalogItemCard(item: item),
            ),
          ),
      ],
    );
  }
}

class _CatalogEmptyState extends StatelessWidget {
  final AppText text;

  const _CatalogEmptyState({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CdbColors.fieldOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CdbColors.lineOf(context)),
      ),
      child: Text(
        text.noCatalogItems,
        style: TextStyle(
          color: CdbColors.textMutedOf(context),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CatalogItemCard extends StatelessWidget {
  final CatalogItemRecord item;

  const _CatalogItemCard({required this.item});

  String _typeLabel(AppText text) {
    return switch (item.type) {
      CatalogItemType.product => text.catalogProduct,
      CatalogItemType.service => text.catalogService,
    };
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final text = AppText.read(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(text.deleteCatalogItem),
        content: Text(text.deleteCatalogItemQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(text.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(text.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!context.mounted) return;

    final store = context.read<AppStore>();
    await CatalogImageService().deleteImage(item.imagePath);
    await store.deleteCatalogItem(item.id);
    if (!context.mounted) return;
    _showCdbNotice(
      context,
      text.catalogItemDeleted,
      type: AppNoticeType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final muted = CdbColors.textMutedOf(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CdbColors.panelOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.isActive
              ? CdbColors.brand.withValues(alpha: 0.12)
              : CdbColors.lineOf(context),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CatalogImageThumb(item: item),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: CdbColors.textStrongOf(context),
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      cdbFormatMoney(item.price),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: CdbColors.brand,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _CatalogPill(
                      label: _typeLabel(text),
                      color: CdbColors.brand,
                    ),
                    if (!item.isActive)
                      _CatalogPill(
                        label: text.catalogInactive,
                        color: CdbColors.warning,
                      ),
                    if (item.unit.isNotEmpty)
                      _CatalogPill(
                        label: '${text.catalogUnit}: ${item.unit}',
                        color: CdbColors.income,
                      ),
                  ],
                ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: text.more,
            onSelected: (value) async {
              if (value == 'edit') {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => _CatalogItemSheet(item: item),
                );
              } else if (value == 'toggle') {
                await context.read<AppStore>().setCatalogItemActive(
                  itemId: item.id,
                  isActive: !item.isActive,
                );
              } else if (value == 'delete') {
                await _confirmDelete(context);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'edit', child: Text(text.edit)),
              PopupMenuItem(
                value: 'toggle',
                child: Text(
                  item.isActive
                      ? text.markCatalogInactive
                      : text.markCatalogActive,
                ),
              ),
              PopupMenuItem(value: 'delete', child: Text(text.delete)),
            ],
          ),
        ],
      ),
    );
  }
}

class _CatalogPill extends StatelessWidget {
  final String label;
  final Color color;

  const _CatalogPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _CatalogImageThumb extends StatelessWidget {
  final CatalogItemRecord item;

  const _CatalogImageThumb({required this.item});

  @override
  Widget build(BuildContext context) {
    final imagePath = item.imagePath;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 48,
        height: 48,
        color: CdbColors.brand.withValues(alpha: 0.10),
        child: imagePath == null || imagePath.isEmpty
            ? Icon(
                item.type == CatalogItemType.product
                    ? Icons.shopping_bag_outlined
                    : Icons.design_services_outlined,
                color: CdbColors.brand,
              )
            : Image.file(
                File(imagePath),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Icon(
                  item.type == CatalogItemType.product
                      ? Icons.shopping_bag_outlined
                      : Icons.design_services_outlined,
                  color: CdbColors.brand,
                ),
              ),
      ),
    );
  }
}

class _CatalogImagePicker extends StatelessWidget {
  final String? imagePath;
  final CatalogItemType type;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback? onRemove;

  const _CatalogImagePicker({
    required this.imagePath,
    required this.type,
    required this.onCamera,
    required this.onGallery,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final hasImage = imagePath != null && imagePath!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CdbColors.fieldOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CdbColors.lineOf(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 74,
                  height: 74,
                  color: CdbColors.panelOf(context),
                  child: hasImage
                      ? Image.file(
                          File(imagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _imageFallback(),
                        )
                      : _imageFallback(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text.catalogPhoto,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: CdbColors.textStrongOf(context),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      text.catalogPhotoHint,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: CdbColors.textMutedOf(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _cdbResponsiveActions(
            children: [
              _CatalogPhotoButton(
                icon: Icons.photo_camera_outlined,
                label: text.takePhoto,
                onTap: onCamera,
              ),
              _CatalogPhotoButton(
                icon: Icons.photo_library_outlined,
                label: text.choosePhoto,
                onTap: onGallery,
              ),
            ],
          ),
          if (hasImage) ...[
            const SizedBox(height: 10),
            _CatalogPhotoButton(
              icon: Icons.delete_outline,
              label: text.removePhoto,
              onTap: onRemove,
              color: CdbColors.warning,
            ),
          ],
        ],
      ),
    );
  }

  Widget _imageFallback() {
    return Icon(
      type == CatalogItemType.product
          ? Icons.shopping_bag_outlined
          : Icons.design_services_outlined,
      color: CdbColors.brand,
      size: 28,
    );
  }
}

class _CatalogPhotoButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;

  const _CatalogPhotoButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = CdbColors.brand,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: CdbColors.panelOf(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.18)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: CdbColors.textStrongOf(context),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogItemSheet extends StatefulWidget {
  final CatalogItemRecord? item;

  const _CatalogItemSheet({this.item});

  @override
  State<_CatalogItemSheet> createState() => _CatalogItemSheetState();
}

class _CatalogItemSheetState extends State<_CatalogItemSheet> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();

  CatalogItemType _type = CatalogItemType.product;
  bool _isActive = true;
  String? _imagePath;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item == null) return;

    _type = item.type;
    _isActive = item.isActive;
    _nameCtrl.text = item.name;
    _priceCtrl.text = item.price.toStringAsFixed(2);
    _descriptionCtrl.text = item.description;
    _unitCtrl.text = item.unit;
    _imagePath = item.imagePath;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _descriptionCtrl.dispose();
    _unitCtrl.dispose();
    super.dispose();
  }

  double _parsePrice(String value) {
    return double.tryParse(value.replaceAll(',', '.').trim()) ?? 0;
  }

  Future<void> _pickImage({required bool fromCamera}) async {
    final text = AppText.read(context);

    try {
      final service = CatalogImageService();
      final path = fromCamera
          ? await service.pickAndStoreFromCamera()
          : await service.pickAndStoreFromGallery();
      if (path == null) return;

      await service.deleteImage(_imagePath);
      if (!mounted) return;
      setState(() => _imagePath = path);
    } catch (_) {
      if (!mounted) return;
      _showCdbNotice(context, text.catalogImageError);
    }
  }

  Future<void> _removeImage() async {
    await CatalogImageService().deleteImage(_imagePath);
    if (!mounted) return;
    setState(() => _imagePath = null);
  }

  Future<void> _save() async {
    final text = AppText.read(context);
    final name = _nameCtrl.text.trim();
    final price = _parsePrice(_priceCtrl.text);

    if (name.isEmpty) {
      _showCdbNotice(context, text.catalogNameRequired);
      return;
    }

    if (price <= 0) {
      _showCdbNotice(context, text.validAmountRequired);
      return;
    }

    final store = context.read<AppStore>();
    final item = widget.item;
    if (item == null) {
      await store.createCatalogItem(
        type: _type,
        name: name,
        price: price,
        description: _descriptionCtrl.text,
        unit: _unitCtrl.text,
        isActive: _isActive,
        imagePath: _imagePath,
      );
    } else {
      await store.updateCatalogItem(
        itemId: item.id,
        type: _type,
        name: name,
        price: price,
        description: _descriptionCtrl.text,
        unit: _unitCtrl.text,
        isActive: _isActive,
        imagePath: _imagePath,
      );
    }

    if (!mounted) return;
    _showCdbNotice(context, text.catalogItemSaved, type: AppNoticeType.success);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    final sheetPadding = _cdbPagePadding(context);

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: CdbColors.panelOf(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(
          sheetPadding,
          12,
          sheetPadding,
          sheetPadding + bottomPadding,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: _cdbSheetMaxHeight(context)),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: CdbColors.lineOf(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: CdbColors.brandGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        color: CdbColors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _isEditing ? text.editCatalogItem : text.addCatalogItem,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: CdbColors.textStrongOf(context),
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _CatalogImagePicker(
                  imagePath: _imagePath,
                  type: _type,
                  onCamera: () => _pickImage(fromCamera: true),
                  onGallery: () => _pickImage(fromCamera: false),
                  onRemove: _imagePath == null ? null : _removeImage,
                ),
                const SizedBox(height: 16),
                Text(
                  text.catalogItemType,
                  style: TextStyle(
                    color: CdbColors.textStrongOf(context),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                _cdbResponsiveActions(
                  children: [
                    _SaleTypeButton(
                      selected: _type == CatalogItemType.product,
                      color: CdbColors.brand,
                      icon: Icons.shopping_bag_outlined,
                      label: text.catalogProduct,
                      onTap: () => setState(() {
                        _type = CatalogItemType.product;
                      }),
                    ),
                    _SaleTypeButton(
                      selected: _type == CatalogItemType.service,
                      color: CdbColors.income,
                      icon: Icons.design_services_outlined,
                      label: text.catalogService,
                      onTap: () => setState(() {
                        _type = CatalogItemType.service;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _Field(label: text.catalogItemName, controller: _nameCtrl),
                const SizedBox(height: 12),
                _Field(
                  label: text.price,
                  controller: _priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: 12),
                _Field(label: text.catalogUnitOptional, controller: _unitCtrl),
                const SizedBox(height: 12),
                _Field(
                  label: text.descriptionOptional,
                  controller: _descriptionCtrl,
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  value: _isActive,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: CdbColors.brand,
                  title: Text(
                    text.catalogActive,
                    style: TextStyle(
                      color: CdbColors.textStrongOf(context),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  onChanged: (value) => setState(() => _isActive = value),
                ),
                const SizedBox(height: 18),
                _PrimaryButton(
                  accent: CdbColors.brand,
                  label: text.saveCatalogItem,
                  icon: Icons.check,
                  onTap: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModuleMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isPlus;

  const _ModuleMenuItem({
    required this.icon,
    required this.label,
    this.isPlus = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        gradient: CdbColors.isDark(context)
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  CdbColors.darkField.withValues(alpha: 0.92),
                  CdbColors.darkPanelSoft.withValues(alpha: 0.92),
                ],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  CdbColors.white.withValues(alpha: 0.92),
                  CdbColors.field.withValues(alpha: 0.72),
                ],
              ),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: CdbColors.brand.withValues(alpha: 0.10)),
      ),
      child: Row(
        children: [
          Icon(icon, color: CdbColors.brand),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: CdbColors.textStrongOf(context),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          if (isPlus) ...[const SizedBox(width: 8), _plusBadge(context)],
        ],
      ),
    );
  }
}
