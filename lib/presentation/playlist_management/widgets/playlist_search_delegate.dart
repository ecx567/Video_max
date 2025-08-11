import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PlaylistSearchDelegate extends SearchDelegate<String> {
  final List<Map<String, dynamic>> playlists;
  final Function(Map<String, dynamic>)? onPlaylistSelected;

  PlaylistSearchDelegate({
    required this.playlists,
    this.onPlaylistSelected,
  });

  @override
  String get searchFieldLabel => 'Buscar listas de reproducción...';

  @override
  ThemeData appBarTheme(BuildContext context) {
    return AppTheme.lightTheme.copyWith(
      appBarTheme: AppTheme.lightTheme.appBarTheme.copyWith(
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        foregroundColor: AppTheme.lightTheme.colorScheme.onSurface,
      ),
      inputDecorationTheme: AppTheme.lightTheme.inputDecorationTheme.copyWith(
        border: InputBorder.none,
        hintStyle: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          onPressed: () => query = '',
          icon: CustomIconWidget(
            iconName: 'clear',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
        ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () => close(context, ''),
      icon: CustomIconWidget(
        iconName: 'arrow_back',
        color: AppTheme.lightTheme.colorScheme.onSurface,
        size: 24,
      ),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return _buildRecentSearches(context);
    }
    return _buildSearchResults(context);
  }

  Widget _buildSearchResults(BuildContext context) {
    final filteredPlaylists = playlists.where((playlist) {
      final name = (playlist["name"] as String).toLowerCase();
      final searchQuery = query.toLowerCase();
      return name.contains(searchQuery);
    }).toList();

    if (filteredPlaylists.isEmpty) {
      return _buildEmptyState(context);
    }

    return ListView.builder(
      padding: EdgeInsets.all(2.w),
      itemCount: filteredPlaylists.length,
      itemBuilder: (context, index) {
        final playlist = filteredPlaylists[index];
        return _buildSearchResultItem(context, playlist);
      },
    );
  }

  Widget _buildSearchResultItem(
      BuildContext context, Map<String, dynamic> playlist) {
    final thumbnails = (playlist["thumbnails"] as List).cast<String>().take(4).toList();
    final videoCount = playlist["videoCount"] as int;
    final duration = playlist["totalDuration"] as String;

    return Card(
      margin: EdgeInsets.only(bottom: 2.h),
      child: ListTile(
        contentPadding: EdgeInsets.all(3.w),
        leading: _buildThumbnailPreview(thumbnails),
        title: Text(
          playlist["name"] as String,
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 0.5.h),
            Row(
              children: [
                CustomIconWidget(
                  iconName: 'play_circle_outline',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 16,
                ),
                SizedBox(width: 1.w),
                Text(
                  '$videoCount videos',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(width: 3.w),
                CustomIconWidget(
                  iconName: 'access_time',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 16,
                ),
                SizedBox(width: 1.w),
                Text(
                  duration,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: CustomIconWidget(
          iconName: 'arrow_forward_ios',
          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          size: 16,
        ),
        onTap: () {
          close(context, playlist["name"] as String);
          onPlaylistSelected?.call(playlist);
        },
      ),
    );
  }

  Widget _buildThumbnailPreview(List<String> thumbnails) {
    return Container(
      width: 15.w,
      height: 15.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: thumbnails.isEmpty
            ? Center(
                child: CustomIconWidget(
                  iconName: 'video_library',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 24,
                ),
              )
            : thumbnails.length == 1
                ? CustomImageWidget(
                    imageUrl: thumbnails[0],
                    width: 15.w,
                    height: 15.w,
                    fit: BoxFit.cover,
                  )
                : GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 1,
                      crossAxisSpacing: 1,
                    ),
                    itemCount: 4,
                    itemBuilder: (context, index) {
                      if (index < thumbnails.length) {
                        return CustomImageWidget(
                          imageUrl: thumbnails[index],
                          width: 7.5.w,
                          height: 7.5.w,
                          fit: BoxFit.cover,
                        );
                      } else {
                        return Container(
                          color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.5),
                        );
                      }
                    },
                  ),
      ),
    );
  }

  Widget _buildRecentSearches(BuildContext context) {
    // Mock recent searches
    final recentSearches = [
      'Favoritos',
      'Música',
      'Películas',
      'Documentales',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.all(4.w),
          child: Text(
            'Búsquedas recientes',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ...recentSearches.map((search) => ListTile(
              leading: CustomIconWidget(
                iconName: 'history',
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              title: Text(search),
              trailing: CustomIconWidget(
                iconName: 'north_west',
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 16,
              ),
              onTap: () => query = search,
            )),
        SizedBox(height: 2.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Text(
            'Sugerencias',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ListTile(
          leading: CustomIconWidget(
            iconName: 'trending_up',
            color: AppTheme.lightTheme.colorScheme.primary,
            size: 24,
          ),
          title: const Text('Videos populares'),
          onTap: () => query = 'populares',
        ),
        ListTile(
          leading: CustomIconWidget(
            iconName: 'new_releases',
            color: AppTheme.lightTheme.colorScheme.primary,
            size: 24,
          ),
          title: const Text('Agregados recientemente'),
          onTap: () => query = 'recientes',
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'search_off',
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 64,
          ),
          SizedBox(height: 2.h),
          Text(
            'No se encontraron resultados',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Intenta con otros términos de búsqueda',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}