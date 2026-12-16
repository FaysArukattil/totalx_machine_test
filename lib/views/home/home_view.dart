import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/user_list_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/network.dart';
import '../../core/utils/snackbar.dart';
import '../../models/user_model.dart';
import '../add_user/add_user_dialog.dart';
import '../widgets/app_loader.dart';
import '../widgets/empty_state.dart';
import 'widgets/search_bar.dart';
import 'widgets/sort_sheet.dart';
import 'widgets/user_tile.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _scrollController = ScrollController();
  double _pullOffset = 0;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadUsers();
      }
    });
  }

  Future<void> _loadUsers() async {
    final controller = context.read<UserListController>();
    await controller.loadInitial();
    if (mounted && controller.error == AppStrings.noInternet) {
      await showNoInternetDialog(context, onRetry: _loadUsers);
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  Future<void> _openUserDialog({UserModel? user}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => AddUserDialog(user: user),
    );
    if (saved == true && mounted) {
      showSnackBar(
        context,
        user == null ? AppStrings.userAdded : AppStrings.userUpdated,
      );
      context.read<UserListController>().refresh();
    }
  }

  Future<void> _confirmDelete(UserModel user) async {
    var isDeleting = false;
    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(AppStrings.deleteUser),
          content: Text('Are you sure you want to delete ${user.name}?'),
          actions: [
            TextButton(
              onPressed: isDeleting
                  ? null
                  : () => Navigator.of(dialogContext).pop(null),
              child: const Text(
                AppStrings.cancel,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: isDeleting
                  ? null
                  : () async {
                      setDialogState(() => isDeleting = true);
                      final ok = await this
                          .context
                          .read<UserListController>()
                          .deleteUser(user.id);
                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop(ok);
                      }
                    },
              child: isDeleting
                  ? const AppLoader(size: 22)
                  : const Text(
                      AppStrings.delete,
                      style: TextStyle(color: AppColors.error),
                    ),
            ),
          ],
        ),
      ),
    );

    if (deleted == null || !mounted) return;
    if (deleted) {
      showSnackBar(context, AppStrings.userDeleted);
    } else if (context.read<UserListController>().error ==
        AppStrings.noInternet) {
      await showNoInternetDialog(context);
    } else {
      showSnackBar(context, AppStrings.somethingWrong);
    }
  }

  Future<void> _confirmSignOut() async {
    var isSigningOut = false;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(AppStrings.signOut),
          content: const Text('Are you sure you want to sign out?'),
          actions: [
            TextButton(
              onPressed: isSigningOut
                  ? null
                  : () => Navigator.of(dialogContext).pop(),
              child: const Text(
                AppStrings.cancel,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: isSigningOut
                  ? null
                  : () async {
                      setDialogState(() => isSigningOut = true);
                      this.context.read<UserListController>().clear();
                      await this.context.read<AuthController>().signOut();
                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop();
                      }
                    },
              child: isSigningOut
                  ? const AppLoader(size: 22)
                  : const Text(
                      AppStrings.signOut,
                      style: TextStyle(color: AppColors.error),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openSortSheet(UserListController controller) async {
    final selected = await showModalBottomSheet<AgeFilter>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SortSheet(selected: controller.filter),
    );
    if (selected != null && mounted) {
      controller.setFilter(selected);
    }
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (_isRefreshing) return false;
    if (notification is OverscrollNotification && notification.overscroll < 0) {
      setState(() {
        _pullOffset = (_pullOffset - notification.overscroll).clamp(0.0, 68.0);
      });
    } else if (notification is ScrollUpdateNotification &&
        notification.metrics.pixels < 0) {
      setState(() {
        _pullOffset = (-notification.metrics.pixels).clamp(0.0, 68.0);
      });
    } else if (notification is ScrollEndNotification && _pullOffset > 0) {
      if (_pullOffset >= 52) {
        _triggerRefresh();
      } else {
        setState(() => _pullOffset = 0);
      }
    }
    return false;
  }

  Future<void> _triggerRefresh() async {
    setState(() {
      _isRefreshing = true;
      _pullOffset = 56;
    });
    try {
      await _loadUsers();
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
          _pullOffset = 0;
        });
      }
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<UserListController>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<UserListController>();
    final users = controller.users;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 60,
        titleSpacing: 16,
        title: const _TotalXWordmark(),
        actions: [
          IconButton(
            tooltip: AppStrings.signOut,
            icon: const Icon(Icons.logout),
            onPressed: _confirmSignOut,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: UserSearchBar(
                    onChanged: (query) =>
                        context.read<UserListController>().search(query),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 46,
                  width: 46,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Material(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => _openSortSheet(controller),
                            child: const Icon(
                              Icons.filter_list,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      if (controller.filter != AgeFilter.all)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Text(
              AppStrings.usersList,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          AnimatedContainer(
            duration: Duration(milliseconds: _isRefreshing ? 200 : 120),
            height: _isRefreshing ? 64 : _pullOffset,
            clipBehavior: Clip.hardEdge,
            decoration: const BoxDecoration(),
            child: const OverflowBox(
              minHeight: 0,
              maxHeight: 64,
              alignment: Alignment.center,
              child: AppLoader(size: 40),
            ),
          ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: _handleScrollNotification,
              child: OrientationBuilder(
                builder: (context, orientation) {
                  return LayoutBuilder(
                    builder: (context, constraints) => _buildBody(
                      controller,
                      users,
                      textTheme,
                      useGrid: orientation == Orientation.landscape ||
                          constraints.maxWidth >= 600,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openUserDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(
    UserListController controller,
    List<UserModel> users,
    TextTheme textTheme, {
    bool useGrid = false,
  }) {
    if (controller.isLoading && users.isEmpty) {
      return const Center(
        child: AppLoader(size: 54),
      );
    }

    if (controller.error != null && users.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 280,
            child: EmptyState(
              icon: Icons.wifi_off_rounded,
              title: controller.error!,
              actionLabel: AppStrings.retry,
              onAction: _loadUsers,
            ),
          ),
        ],
      );
    }

    if (users.isEmpty) {
      final hasFilters =
          controller.query.isNotEmpty || controller.filter != AgeFilter.all;
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 280,
            child: EmptyState(
              icon: Icons.people_outline,
              title: AppStrings.noUsers,
              subtitle: hasFilters ? null : AppStrings.noUsersHint,
            ),
          ),
        ],
      );
    }

    if (useGrid) {
      return GridView.builder(
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 12,
          mainAxisExtent: 92,
        ),
        itemCount: users.length + (controller.isLoadingMore ? 1 : 0),
        itemBuilder: (_, index) {
          if (index >= users.length) {
            return const Center(child: AppLoader(size: 36));
          }
          final user = users[index];
          return UserTile(
            user: user,
            onEdit: () => _openUserDialog(user: user),
            onDelete: () => _confirmDelete(user),
          );
        },
      );
    }

    return ListView.separated(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
      itemCount: users.length + (controller.isLoadingMore ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        if (index >= users.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: AppLoader(size: 36),
            ),
          );
        }
        final user = users[index];
        return UserTile(
          user: user,
          onEdit: () => _openUserDialog(user: user),
          onDelete: () => _confirmDelete(user),
        );
      },
    );
  }
}

class _TotalXWordmark extends StatelessWidget {
  const _TotalXWordmark();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'TOTAL-',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(width: 2),
        ClipPath(
          clipper: _AngledBadgeClipper(),
          child: Container(
            color: const Color(0xFFF2E500),
            padding: const EdgeInsets.fromLTRB(7, 3, 7, 5),
            child: const Text(
              'X',
              style: TextStyle(
                color: Colors.black,
                fontSize: 19,
                fontWeight: FontWeight.w800,
                height: 1.0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AngledBadgeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.78)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
