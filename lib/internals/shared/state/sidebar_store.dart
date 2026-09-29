import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the sidebar is collapsed to its icon-only rail — mirrors the
/// design's `sidebarCollapsed` state + `toggleSidebar`.
class SidebarCollapsedStore extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final sidebarCollapsedStoreProvider =
    NotifierProvider<SidebarCollapsedStore, bool>(SidebarCollapsedStore.new);

/// Id of the course currently expanded in the sidebar's course tree, or
/// `null` when every course is collapsed — mirrors `expandedCourse`.
class ExpandedCourseStore extends Notifier<String?> {
  @override
  String? build() => 'adv-prog';

  void toggle(String courseId) =>
      state = state == courseId ? null : courseId;

  void expand(String courseId) => state = courseId;
}

final expandedCourseStoreProvider =
    NotifierProvider<ExpandedCourseStore, String?>(ExpandedCourseStore.new);
