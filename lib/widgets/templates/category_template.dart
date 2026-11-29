import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:link_chest/database/models/category_model.dart';
import 'package:link_chest/database/models/link_model.dart';
import 'package:link_chest/providers/link_provider.dart';
import 'package:link_chest/services/sync/sync_service.dart';
import 'package:link_chest/utils/shared/link_menu_handlers.dart';
import 'package:link_chest/widgets/atoms/empty_state.dart';
import 'package:link_chest/widgets/organisms/link_card.dart';
import 'package:provider/provider.dart';

class CategoryTemplate extends StatefulWidget {
  final CategoryModel category;
  const CategoryTemplate({super.key, required this.category});

  @override
  State<CategoryTemplate> createState() => _CategoryTemplateState();
}

class _CategoryTemplateState extends State<CategoryTemplate> {
  Future<void> _refresh() async {
    final SyncService sync = SyncService.instance;
    if (sync.isRunning) return;
    await sync.syncNow();
  }

  @override
  Widget build(BuildContext context) {
    final LinkProvider linkProvider = Provider.of<LinkProvider>(context);
    final List<LinkModel> links = widget.category.id == null
        ? const <LinkModel>[]
        : linkProvider.byCategory(widget.category.id!);
    final bool isL = MediaQuery.of(context).size.width >= 600;
    final bool isXL = MediaQuery.of(context).size.width >= 1000;

    final LinkMenuHandlers menuHandlers = LinkMenuHandlers(context: context);
    final Color refreshColor = Theme.of(context).colorScheme.primary;

    if (links.isEmpty) {
      return RefreshIndicator(
        color: refreshColor,
        onRefresh: _refresh,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: const EmptyState(),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: refreshColor,
      onRefresh: _refresh,
      child: MasonryGridView.count(
        physics: const AlwaysScrollableScrollPhysics(),
        crossAxisCount: isXL ? 3 : isL ? 2 : 1,
        mainAxisSpacing: 10,
        crossAxisSpacing: 0,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: links.length,
        itemBuilder: (context, index) {
          final LinkModel link = links[index];

          return LinkCard(
            key: ValueKey(link.url),
            title: link.title,
            description: link.description,
            url: link.url,
            categoryId: widget.category.id,
            isLocked: link.status.value == "private",
            isPendingSync: link.isPendingSync,
            hasSyncError: link.hasSyncError,
            onOpen: () => menuHandlers.handleOpen(link.url),
            onCopy: () => menuHandlers.handleCopy(link.url),
            onShare: () => menuHandlers.handleShare(link),
            onLock: () => menuHandlers.handleLock(link),
            onDelete: () => menuHandlers.handleDelete(link.id),
            onMoveTo: (category) => menuHandlers.handleMoveTo(link.id, category),
            onEdit: () => menuHandlers.handleEdit(link, widget.category),
          );
        },
      ),
    );
  }
}
