---
name: pagination
description: >
  Implement pagination in Flutter lists using Riverpod. Covers offset-based and cursor-based pagination, 
  infinite scrolling with ListView/SliverList, and state management. Use when displaying large datasets.
---

# Pagination & Infinite Scrolling (Riverpod)

## Purpose
Load large datasets efficiently. Based on the Riverpod official documentation for pagination and infinite scrolling.

## 1. State Management (AsyncNotifier)
Use an `AsyncNotifier` that holds a `List<T>`. It must have a `fetchNextPage` method that appends to the state.

```dart
@riverpod
class PostsController extends _$PostsController {
  int _page = 1;
  bool _hasMore = true;

  @override
  FutureOr<List<Post>> build() async {
    return ref.watch(postRepositoryProvider).fetchPosts(page: _page);
  }

  Future<void> fetchNextPage() async {
    if (state.isLoading || !_hasMore) return;

    state = const AsyncLoading(); // Temporarily loading
    state = await AsyncValue.guard(() async {
      _page++;
      final newPosts = await ref.read(postRepositoryProvider).fetchPosts(page: _page);
      if (newPosts.isEmpty) _hasMore = false;
      
      // Append new posts to old posts
      return [...?state.value, ...newPosts];
    });
  }
}
```

## 2. UI Implementation (ScrollController)
Use a `ScrollController` attached to the `ListView` to detect when the user reaches the bottom.

```dart
class _PostsListState extends ConsumerState<PostsList> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        ref.read(postsControllerProvider.notifier).fetchNextPage();
      }
    });
  }
  // ...
}
```

## 3. Handling the Loading Indicator
Do not replace the entire list with a spinner when loading the next page. Show the existing list, and append a small `CircularProgressIndicator` at the very bottom.

```dart
return ListView.builder(
  itemCount: posts.length + (isLoadingMore ? 1 : 0),
  itemBuilder: (context, index) {
    if (index == posts.length) {
      return Center(child: CircularProgressIndicator());
    }
    return PostTile(post: posts[index]);
  },
);
```

## Checklist for AI
- [ ] Is an `AsyncNotifier` used to append data rather than overwriting it?
- [ ] Is the loading indicator shown *at the bottom of the list* rather than replacing the whole list?
- [ ] Is there a check (`_hasMore`) to prevent infinite API calls when no more data exists?
