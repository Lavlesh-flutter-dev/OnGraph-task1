import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ongraph_test1/utils/app_size.dart';
import '../controllers/user_list_controller.dart';

class UserListView extends StatelessWidget {
  UserListView({super.key});

  final UserListController controller = Get.put(UserListController());

  @override
  Widget build(BuildContext context) {
    // final bool isTablet = MediaQuery.of(context).size.width >= 600;

    final bool isTablet = AppSize.isTablet(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Users List',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isTablet ? 24 : 20,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.02),
            ],
          ),
        ),
        child: Column(
          children: [
            // Search Section
            _buildSearchSection(context, isTablet),

            // Users Count
            _buildUsersCount(isTablet),

            // Users List
            Expanded(child: _buildUsersList(context, isTablet)),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSection(BuildContext context, bool isTablet) {
    return Padding(
      padding: EdgeInsets.all(isTablet ? 16 : 12),
      child: TextField(
        controller: controller.searchController,
        onChanged: controller.searchUsers,
        decoration: InputDecoration(
          hintText: 'Search users by name...',
          prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
          suffixIcon: Obx(
            () => controller.searchQuery.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.clear, size: 20, color: Colors.grey[600]),
                    onPressed: () {
                      controller.searchQuery.value = '';
                      controller.searchController.clear();
                      controller.searchUsers('');
                      FocusScope.of(context).unfocus();
                    },
                  )
                : const SizedBox.shrink(),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.primary,
              width: 2,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          isDense: true,
        ),
        style: TextStyle(fontSize: isTablet ? 16 : 14),
      ),
    );
  }

  Widget _buildUsersCount(bool isTablet) {
    return Obx(
      () => Padding(
        padding: EdgeInsets.symmetric(horizontal: isTablet ? 20 : 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Users (${controller.filteredUsers.length})',
              style: TextStyle(
                fontSize: isTablet ? 18 : 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            if (controller.searchQuery.isNotEmpty)
              Text(
                'Search: "${controller.searchQuery.value}"',
                style: TextStyle(
                  fontSize: isTablet ? 14 : 12,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersList(BuildContext context, bool isTablet) {
    return Obx(() {
      if (controller.isLoading.value) {
        return _buildLoadingState(context, isTablet);
      } else if (controller.errorMessage.isNotEmpty) {
        return _buildErrorState(context, isTablet);
      } else if (controller.filteredUsers.isEmpty) {
        return _buildEmptyState(context, isTablet);
      }

      return RefreshIndicator(
        onRefresh: controller.getUsers,
        color: Theme.of(context).colorScheme.primary,
        backgroundColor: Colors.white,
        child: isTablet ? _buildTabletGrid(context) : _buildMobileList(context),
      );
    });
  }

  Widget _buildMobileList(BuildContext context) {
    return ListView.builder(
      itemCount: controller.filteredUsers.length,
      itemBuilder: (context, index) {
        final user = controller.filteredUsers[index];
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(8),
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.7),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    user.name[0].toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              title: Text(
                user.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        SizedBox(
                          width: AppSize.width(
                            context: context,
                            frictionalWidth: 0.004,
                          ),
                        ),
                        Text(
                          user.userName,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                     SizedBox(height: AppSize.height(context: context, frictionalHeight: 0.002)),
                    Row(
                      children: [
                        Icon(
                          Icons.email_outlined,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                         SizedBox(width:  AppSize.height(context: context, frictionalHeight: 0.004),),
                        Expanded(
                          child: Text(
                            user.email,
                            style: TextStyle(color: Colors.grey[600]),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabletGrid(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 2.0,
      ),
      itemCount: controller.filteredUsers.length,
      itemBuilder: (context, index) {
        final user = controller.filteredUsers[index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: AppSize.width(context: context, frictionalWidth: 0.06),
                  height: AppSize.height(context: context, frictionalHeight: 0.06),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.7),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      user.name[0].toUpperCase(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                // const SizedBox(width: 16),
                 SizedBox(width:  AppSize.width(context: context, frictionalWidth: 0.016),),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // const SizedBox(height: 4),
                        SizedBox(height:  AppSize.height(context: context, frictionalHeight: 0.004),),
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          // const SizedBox(width: 4),
                          SizedBox(width:  AppSize.width(context: context, frictionalWidth: 0.004),),
                          Text(
                            user.userName,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      // const SizedBox(height: 2),
                      SizedBox(height:  AppSize.height(context: context, frictionalHeight: 0.002),),
                      Row(
                        children: [
                          Icon(
                            Icons.email_outlined,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          // const SizedBox(width: 4),
                          SizedBox(width:  AppSize.width(context: context, frictionalWidth: 0.004),),
                          Expanded(
                            child: Text(
                              user.email,
                              style: TextStyle(color: Colors.grey[600]),
                              overflow: TextOverflow.ellipsis,
                            ),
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
      },
    );
  }

  Widget _buildLoadingState(BuildContext context, bool isTablet) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).colorScheme.primary,
            ),
            strokeWidth: 3,
          ),
          // const SizedBox(height: 16),
          SizedBox(height: AppSize.height(context: context, frictionalHeight: 0.016)),
          Text(
            'Please wait...',
            style: TextStyle(
              fontSize: isTablet ? 18 : 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, bool isTablet) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(isTablet ? 40 : 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: isTablet ? 80 : 60,
              color: Colors.red[300],
            ),
            // const SizedBox(height: 20),
            SizedBox(height: AppSize.height(context: context, frictionalHeight: 0.02)),
            Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: isTablet ? 22 : 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
            // const SizedBox(height: 12),
            SizedBox(height: AppSize.height(context: context, frictionalHeight: 0.012)),
            Text(
              controller.errorMessage.value,
              style: TextStyle(
                fontSize: isTablet ? 16 : 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            // const SizedBox(height: 20),
            SizedBox(height: AppSize.height(context: context, frictionalHeight: 0.02)),
            ElevatedButton.icon(
              onPressed: controller.getUsers,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 30 : 20,
                  vertical: isTablet ? 16 : 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isTablet) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(isTablet ? 40 : 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: isTablet ? 80 : 60,
              color: Colors.grey[400],
            ),
            // const SizedBox(height: 20),
            SizedBox(height: AppSize.height(context: context, frictionalHeight: 0.02)),
            Text(
              'No Users Found',
              style: TextStyle(
                fontSize: isTablet ? 22 : 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            // const SizedBox(height: 12),
            SizedBox(height: AppSize.height(context: context, frictionalHeight: 0.012)),
            Text(
              controller.searchQuery.isEmpty
                  ? 'No users available at the moment'
                  : 'No users found for "${controller.searchQuery.value}"',
              style: TextStyle(
                fontSize: isTablet ? 16 : 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            if (controller.searchQuery.isNotEmpty) ...[
              // const SizedBox(height: 20),
              SizedBox(height: AppSize.height(context: context, frictionalHeight: 0.02)),
              OutlinedButton.icon(
                onPressed: () {
                  controller.searchQuery.value = '';
                  controller.searchController.clear();
                  FocusScope.of(context).unfocus();
                  controller.searchUsers('');
                },
                icon: const Icon(Icons.clear),
                label: const Text('Clear Search'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
