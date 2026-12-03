import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/shopping_list_page/bloc/shopping_list_bloc/shopping_list_bloc.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import '../../../router/app_routes.dart';
import '../../../services/shopping_list_hive.dart';
import '../../../utils/widgets/custom_scaffold/custom_scaffold.dart';

class ShoppingListPage extends StatefulWidget {
  const ShoppingListPage({super.key});

  @override
  State<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  final List<ShoppingItem> items = [];
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isAddingItem = false;

  @override
  void initState() {
    super.initState();

    _loadLastList();

    _focusNode.addListener(() {
      if (!_focusNode.hasFocus && _isAddingItem) {
        setState(() {
          _controller.clear();
          _isAddingItem = false;
        });
      }
    });
  }

  Future<void> _loadLastList() async {
    final lastItems = await ShoppingListHiveHelper.getLastList();
    if (lastItems.isNotEmpty && mounted) {
      setState(() {
        items.clear();
        items.addAll(lastItems.map((name) => ShoppingItem(name: name)));
      });
    }
  }

  void _saveCurrentList() {
    final names = items.map((e) => e.name).toList();
    ShoppingListHiveHelper.saveCurrentList(names);
  }

  void _addItem() {
    setState(() => _isAddingItem = true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  void _submitItem() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        items.add(ShoppingItem(name: text, isChecked: true));
        _controller.clear();
        _isAddingItem = false;
      });
      _saveCurrentList();
    }
  }

  void _removeItem(int index) {
    setState(() => items.removeAt(index));
    _saveCurrentList(); // Save instantly
  }

  void _toggleItem(int index) {
    setState(() => items[index].isChecked = !items[index].isChecked);
    // Optional: don't save on toggle
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;
    return CustomScaffold(
      showViewCart: false,
      backgroundColor: ds.bg,
      appBar: AppBar(
        backgroundColor: ds.surface,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.shoppingList,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: ds.textStrong,
                fontFamily: AppTheme.fontFamily,
              ),
            ),
            Text(
              '${items.length} ${l10n.itemsAdded}',
              style: TextStyle(color: ds.textMuted, fontSize: 12, fontFamily: AppTheme.fontFamily),
            ),
          ],
        ),
        centerTitle: false,
      ),
      body: GestureDetector(
        onTap: () {},
        behavior: HitTestBehavior.opaque,
        // Tablets: the composer is a centred DsSize.maxFormWidth column.
        child: DsContent(
          maxWidth: DsLayout.capFor(context, tablet: DsSize.maxFormWidth),
          child: Column(
            children: [
              Expanded(
                child: items.isEmpty && !_isAddingItem
                    ? _buildEmptyState()
                    : _buildListWithItems(),
              ),
              _buildBottomButton(),
            ],
          ),
        ),
      ),
    );
  }

  /// The composer: one white card with a checkbox row per item, the new-item field and the "List item" button.
  Widget _buildListWithItems() {
    final ds = context.ds;
    return ListView(
      padding: const EdgeInsets.all(DsSpace.lg),
      children: [
        DsCard(
          padding: const EdgeInsets.symmetric(vertical: DsSpace.sm),
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) Divider(height: 1, thickness: 1, indent: DsSpace.lg, color: ds.divider),
                _buildListItem(i),
              ],
              if (_isAddingItem) ...[
                if (items.isNotEmpty) Divider(height: 1, thickness: 1, indent: DsSpace.lg, color: ds.divider),
                _buildAddItemField(),
              ],
            ],
          ),
        ),
        const SizedBox(height: DsSpace.md),
        // "Add Item" button at bottom
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: DsButton(
            label: AppLocalizations.of(context)!.listItem,
            variant: DsButtonVariant.tonal,
            icon: Icons.add_rounded,
            expand: false,
            onPressed: _addItem,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    return DsEmptyState(
      icon: Icons.shopping_cart_outlined,
      title: l10n.yourShoppingListIsEmpty,
      message: l10n.addItemsToGetStarted,
      actionLabel: l10n.addFirstItem,
      onAction: _addItem,
    );
  }

  Widget _buildAddItemField() {
    final ds = context.ds;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: DsSpace.lg, end: DsSpace.xs),
      child: Row(
        children: [
          Icon(Icons.check_box_outline_blank_rounded, color: ds.textMuted),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              cursorColor: ds.brand,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: AppLocalizations.of(context)!.typeItemName,
                hintStyle: TextStyle(color: ds.textMuted),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: DsSpace.lg),
              ),
              style: TextStyle(fontSize: 16, color: ds.textStrong),
              onSubmitted: (_) => _submitItem(),
            ),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context)?.add,
            icon: const Icon(Icons.add_rounded, size: 24),
            onPressed: _submitItem,
            color: ds.brandText,
          ),
        ],
      ),
    );
  }

  Widget _buildListItem(int index) {
    final ds = context.ds;
    return Row(
      children: [
        const SizedBox(width: DsSpace.xs),
        Checkbox(
          value: items[index].isChecked,
          onChanged: (_) => _toggleItem(index),
        ),
        Expanded(
          child: Text(
            items[index].name,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: ds.textStrong),
          ),
        ),
        IconButton(
          tooltip: AppLocalizations.of(context)?.removeItem,
          icon: Icon(Icons.close_rounded, size: 20, color: ds.textMuted),
          onPressed: () => _removeItem(index),
        ),
      ],
    );
  }

  Widget _buildBottomButton() {
    return items.isNotEmpty ? DsBottomBar(
      child: DsButton(
        label: AppLocalizations.of(context)!.startShopping,
        icon: Icons.arrow_forward_rounded,
        onPressed: () {
          final keywords = items.where((e) => e.isChecked).map((e) => e.name).join(',');
          if (keywords.isEmpty) {
            ToastManager.show(
              context: context,
              message: AppLocalizations.of(context)!.atleast1ItemIsRequired,
            );
            return;
          }

          context.read<ShoppingListBloc>().add(CreateShoppingList(keywords: keywords));
          GoRouter.of(context).push(AppRoutes.shoppingListResult);
        },
      ),
    ) : const SizedBox.shrink();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }
}

class ShoppingItem {
  String name;
  bool isChecked;

  ShoppingItem({required this.name, this.isChecked = false});
}